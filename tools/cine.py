"""The 0.3.0 trailer: records the crane shot down the Calle Real frame by frame (selftest --cine --grabar, cine.gd)
and puts the song under it (the radio's «Las dos puertas»).

    python tools/cine.py            record and cut: logs/cine/matritellus_0.3.0_trailer.mp4
    python tools/cine.py --cut      only cut again from the recording already made
"""
import subprocess, sys, os, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GODOT = "C:/Users/luis_/Fable/tools/godot/Godot_v4.7.2-stable_win64_console.exe"
FFMPEG = "C:/Users/luis_/AppData/Local/Microsoft/WinGet/Links/ffmpeg.exe"
OUT = os.path.join(ROOT, "logs", "cine")
FRAMES = os.path.join(OUT, "frames")
MP4 = os.path.join(OUT, "matritellus_0.3.0_trailer.mp4")
LENGTH = 76.0
FPS = 60


def record():
    os.makedirs(OUT, exist_ok=True)
    cmd = [GODOT, "--path", os.path.join(ROOT, "godot"), "--fixed-fps", str(FPS),
           "--resolution", "1920x1080", "--", "--selftest", "--cine", "--grabar", "--luz=2"]
    with open(os.path.join(ROOT, "logs", "cine_record.log"), "w", encoding="utf-8") as log:
        r = subprocess.run(cmd, stdout=log, stderr=subprocess.STDOUT, timeout=3600)
    print("recorded", r.returncode, len(glob.glob(os.path.join(FRAMES, "f_*.jpg"))), "frames")


def cut():
    song = glob.glob(os.path.join(ROOT, "godot", "radio", "radio1", "04_*.ogg"))[0]
    end = LENGTH
    fc = (f"[1:a]atrim=0:{end},asetpts=PTS-STARTPTS,afade=t=in:d=1.0,afade=t=out:st={end - 4.5}:d=4.5[a];"
          f"[0:v]scale=1920:1080:flags=lanczos,fade=t=in:d=1.5,fade=t=out:st={end - 1.5}:d=1.5,format=yuv420p[v]")
    cmd = [FFMPEG, "-y", "-v", "error", "-framerate", str(FPS), "-i", os.path.join(FRAMES, "f_%05d.jpg"), "-i", song, "-filter_complex", fc, "-map", "[v]", "-map", "[a]",
           "-t", str(end), "-c:v", "libx264", "-crf", "18", "-preset", "slow", "-c:a", "aac", "-b:a", "192k",
           "-movflags", "+faststart", MP4]
    subprocess.run(cmd, check=True)
    print("cut", MP4, os.path.getsize(MP4) // 1048576, "MB")


if __name__ == "__main__":
    if "--cut" not in sys.argv:
        record()
    cut()
