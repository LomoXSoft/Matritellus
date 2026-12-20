"""Run the update logic in a small isolated Godot project without Play or network."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[2]
engine = sys.argv[1] if len(sys.argv)>1 else "godot"
with tempfile.TemporaryDirectory(prefix="matritellus-update-") as tmp:
    project = Path(tmp)
    shutil.copyfile(root/"godot/scripts/actualiza.gd", project/"actualiza.gd")
    shutil.copyfile(Path(__file__).with_name("prueba_actualiza.gd"), project/"test.gd")
    (project/"project.godot").write_text('config_version=5\n[application]\nconfig/name="UpdateTest"\nrun/main_scene="res://test.tscn"\n[autoload]\nLoc="*res://loc.gd"\n', encoding="utf8")
    (project/"loc.gd").write_text("extends Node\nfunc t(key: String) -> String:\n\treturn key\n", encoding="utf8")
    (project/"test.tscn").write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://test.gd" id="1"]\n[node name="Test" type="Node"]\nscript = ExtResource("1")\n', encoding="utf8")
    result = subprocess.run([engine,"--headless","--path",tmp,"--quit-after","240"], cwd=tmp,
        env={**os.environ,"APPDATA":tmp,"LOCALAPPDATA":tmp,"XDG_DATA_HOME":tmp},
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace", timeout=45)
    print(result.stdout)
    if result.returncode or "SCRIPT ERROR:" in result.stdout or "PLAY_CHECKS " not in result.stdout or " FAILED 0" not in result.stdout:
        raise SystemExit(1)
