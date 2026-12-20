"""Filtra localmente la salida de dumpsys activity exit-info recibida por entrada estándar."""
import argparse
from datetime import datetime
import json
import re
import sys

BASE = "com.lomoxgames.matritellus"
PACKAGES = {"play": BASE, "laboratorio": BASE + ".perf055", "sonda": BASE + ".exitprobe"}


def local_time(value):
    moment = datetime.fromisoformat(value)
    if moment.tzinfo is not None:
        raise ValueError("Usa la hora local del teléfono sin zona")
    return moment


def latest(text, package, since, until):
    """Devuelve solo datos estructurados del proceso principal en la ventana solicitada."""
    if package not in PACKAGES.values() or since > until:
        raise ValueError("Paquete o intervalo incorrecto")
    selected = None
    for group in re.split(r"(?m)^[ \t]*package:[ \t]*", text)[1:]:
        if group.partition("\n")[0].strip() != package:
            continue
        for event in re.split(r"(?m)^[ \t]*ApplicationExitInfo #\d+:", group)[1:]:
            stamp = re.search(r"(?m)^\s*timestamp=(\d{4}-\d\d-\d\d \d\d:\d\d:\d\d(?:\.\d+)?)\s+pid=", event)
            main = re.search(r"(?m)^\s*process=(\S+)\s+reason=(\d+)\b([^\r\n]*)", event)
            if not stamp or not main or main[1] != package:
                continue
            try:
                moment = local_time(stamp[1])
            except ValueError:
                continue
            if not since <= moment <= until or (selected and moment <= selected[0]):
                continue
            result = {"hora": moment.isoformat(timespec="milliseconds"), "motivo": int(main[2])}
            for key, label in [("subreason", "submotivo"), ("status", "estado")]:
                number = re.search(r"\b" + key + r"=(-?\d+)\b", main[3])
                if number:
                    result[label] = int(number[1])
            importance = re.search(r"(?m)^\s*importance=(\d+)\b", event)
            if importance:
                result["importancia"] = int(importance[1])
            selected = moment, result
    return selected[1] if selected else None


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--perfil", choices=PACKAGES, default="play")
    parser.add_argument("--desde", type=local_time, required=True)
    parser.add_argument("--hasta", type=local_time, required=True)
    args = parser.parse_args()
    if args.hasta < args.desde:
        parser.error("Las horas deben ir de la más antigua a la más reciente")
    data = sys.stdin.buffer.read(4 * 1024 * 1024 + 1)
    if len(data) > 4 * 1024 * 1024:
        parser.error("Entrada demasiado grande. Limita la consulta a Matritellus")
    encoding = "utf-16" if data.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
    result = latest(data.decode(encoding, errors="replace"), PACKAGES[args.perfil], args.desde, args.hasta)
    if result is None:
        print("Sin salida verificable del proceso principal en ese intervalo.")
        return 1
    print(json.dumps(result, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
