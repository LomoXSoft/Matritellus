"""Run with python tools/instalador/test_preparacion.py. No Godot, registry or real installation."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tarfile
import tempfile
import unittest
import zipfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import make_linux

WIN = os.name == 'nt'
BASH = shutil.which('bash') if not WIN else shutil.which('bash', path=r'C:\Program Files\Git\bin')
CSC = Path(r'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe')


def run(folder, *args, **env):
    p = subprocess.run(args, cwd=folder, env={**os.environ, **env}, timeout=18,
                       creationflags=subprocess.CREATE_NO_WINDOW if WIN else 0,
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if p.returncode:
        raise AssertionError((p.returncode, p.stdout.decode('utf8', 'replace')))
    return p.stdout.decode('utf8')


class PrepareTests(unittest.TestCase):
    @unittest.skipUnless(BASH, 'Bash not installed')
    def test_linux(self):
        for mode, expected in [('ok', 'ya está preparado'), ('error', 'Preparación incompleta'), ('close', 'cancelado'),
                               ('slow', 'límite de 5 minutos'), ('headless', 'sin pantalla'),
                               ('no_timeout', 'Sin la herramienta timeout')]:
            with self.subTest(mode=mode), tempfile.TemporaryDirectory(prefix='instalar test ') as folder:
                root = Path(folder)
                (root / 'radio').mkdir()
                (root / 'bin').mkdir()
                for name in ['Matritellus.pck', 'icon.png', 'desinstalar.sh', 'LEEME.txt']:
                    (root / name).touch()
                for name, body in [('bin/notify-send', 'echo "$2" >> "$HOME/notices"'),
                                   ('Matritellus.x86_64', '''echo "$*" >> "$HOME/runs"
case "$MODE" in
    error) exit 2 ;;
    close) exit 3 ;;
    slow) exec sleep 8 ;;
esac''')]:
                    path = root / name
                    path.write_text('#!/bin/bash\n' + body + '\n', encoding='utf8', newline='\n')
                    path.chmod(0o755)
                script = make_linux.INSTALAR.replace('300s ', '1s ')
                if mode == 'no_timeout':
                    script = script.replace('if command -v timeout', 'if false')
                (root / 'instalar.sh').write_text(script, encoding='utf8', newline='\n')
                out = run(folder, BASH, '--noprofile', '--norc', '-c',
                          'export HOME="$PWD/home" PATH="$PWD/bin:/usr/bin:/bin"; bash ./instalar.sh',
                          MODE=mode, DISPLAY='' if mode == 'headless' else ':1', WAYLAND_DISPLAY='')
                self.assertIn(expected, out)
                home = root / 'home'
                self.assertTrue((home / '.local/share/applications/matritellus.desktop').exists())
                if mode == 'no_timeout':
                    self.assertFalse((home / 'runs').exists())
                else:
                    flags = '--headless --audio-driver Dummy ' if mode == 'headless' else ''
                    self.assertEqual((home / 'runs').read_text().splitlines(), [flags + '-- --preparar'])
                if mode != 'headless':
                    self.assertIn(expected, (home / 'notices').read_text(encoding='utf8'))

    @unittest.skipUnless(BASH, 'Bash not installed')
    def test_linux_update(self):
        source = (HERE.parents[1] / 'godot/scripts/actualiza.gd').read_text(encoding='utf8')
        script = source.split('static func _linux_update_script()', 1)[1].split('"""')[1]
        with tempfile.TemporaryDirectory(prefix='actualizar test ') as folder:
            root = Path(folder)
            (root / 'apply_update.sh').write_text(script, encoding='utf8', newline='\n')
            package = root / 'Matritellus'
            (package / 'radio').mkdir(parents=True)
            for name in ['Matritellus.pck', 'icon.png']:
                (package / name).touch()
            (package / 'Matritellus.x86_64').write_text('#!/bin/bash\necho "play $*" >> "$HOME/runs"\n',
                                                       encoding='utf8', newline='\n')
            with tarfile.open(root / 'update.tar.gz', 'w:gz') as archive:
                archive.add(package, arcname='Matritellus')
            run(folder, BASH, '--noprofile', '--norc', '-c', '''
export HOME="$PWD/home" TMPDIR="$PWD" PATH=/usr/bin:/bin
bash ./apply_update.sh 999999 "$PWD/update.tar.gz" "$HOME/game" || exit 1
for _ in {1..50}; do [[ -s "$HOME/runs" ]] && break; sleep .1; done''')
            self.assertEqual((root / 'home/runs').read_text().splitlines(), ['play '])

    @unittest.skipUnless(CSC.exists(), 'Requires Windows .NET Framework')
    def test_windows(self):
        with tempfile.TemporaryDirectory(prefix='instalar test ') as folder:
            root = Path(folder)
            opts = ['/nologo', '/codepage:65001', '/r:System.IO.Compression.dll', '/r:System.Windows.Forms.dll',
                    '/r:System.Drawing.dll', '/target:winexe']
            for name in ['setup', 'remove']:
                defines = ['/define:UNINSTALL'] if name == 'remove' else []
                run(folder, CSC, *opts, *defines, '/out:' + name + '.exe', HERE / 'Instalador.cs')
            # Keep the actual BackgroundWorker, UI and launch logic, replacing just the OS installation.
            src = (HERE / 'Instalador.cs').read_text(encoding='utf8')
            start = src.index('{', src.index('static void Install('))
            end = src.index('\n    }', start) + len('\n    }')
            src = src[:start] + '{ }\n' + src[end:]
            src = src.replace('class Setup : Form', 'partial class Setup : Form').replace('PREPARE_FOR = 300;', 'PREPARE_FOR = 1;')
            (root / 'fixture.cs').write_text(src + '\n' + HARNESS, encoding='utf8')
            with zipfile.ZipFile(root / 'payload.zip', 'w'):
                pass
            run(folder, CSC, *opts, '/main:Fixture', '/resource:payload.zip,payload.zip', 'fixture.cs')
            shutil.copyfile(root / 'fixture.exe', root / 'Matritellus.exe')
            for mode in ('ok', 'error', 'close', 'slow', 'update', 'silent', 'silent_launch', 'missing'):
                with self.subTest(mode=mode):
                    if mode == 'missing':
                        (root / 'Matritellus.exe').unlink()
                    run(folder, root / 'fixture.exe', MODE=mode)
                    if mode != 'missing':
                        args = (root / 'runs').read_text().splitlines()
                        self.assertEqual(args, [''] if mode in ('update', 'silent_launch') else ['-- --preparar'])
                        (root / 'runs').unlink()


HARNESS = r'''
class Fixture {
    [STAThread]
    static int Main(string[] args) {
        string mode = Environment.GetEnvironmentVariable("MODE");
        if (Path.GetFileName(Assembly.GetExecutingAssembly().Location) == "Matritellus.exe") {
            File.AppendAllText("runs", String.Join(" ", args) + "\n");
            if (mode == "slow") Thread.Sleep(8000);
            return mode == "error" ? 2 : mode == "close" ? 3 : 0;
        }
        Application.SetUnhandledExceptionMode(UnhandledExceptionMode.ThrowException);
        if (mode.StartsWith("silent")) return Setup.CheckSilent(mode);
        Application.EnableVisualStyles();
        try { using (Setup s = new Setup()) return s.Check(mode); }
        catch (Exception e) { Console.WriteLine(e); return 99; }
    }
}
partial class Setup {
    bool Fits() {
        return TextRenderer.MeasureText(blurb.Text, blurb.Font, new Size(blurb.Width, 1000),
            TextFormatFlags.WordBreak).Height <= blurb.Height;
    }

    public static int CheckSilent(string mode) {
        string path = Directory.GetCurrentDirectory();
        File.WriteAllText("Matritellus.pck", "");
        int rc = Main(new string[] { "/silent", "/update", "/nodesktop", "/dir=" + path,
                                    mode == "silent_launch" ? "/launch" : "" });
        for (int i = 0; i < 200 && !File.Exists("runs"); i++) Thread.Sleep(10);
        return rc;
    }

    public int Check(string mode) {
        dir = Directory.GetCurrentDirectory();
        bar.Maximum = 1000;
        if (mode == "update") ConfigureAutoUpdate(dir, 0, true);
        bool finished = false, preparing = false, fits = Fits();
        work.ProgressChanged += delegate {
            if (bar.Style == ProgressBarStyle.Marquee) preparing = true;
            fits &= Fits();
        };
        work.RunWorkerCompleted += delegate { finished = true; };
        work.RunWorkerAsync(false);
        Stopwatch timer = Stopwatch.StartNew();
        while (!finished && timer.ElapsedMilliseconds < 10000) {
            Application.DoEvents();
            Thread.Sleep(10);
        }
        if (!finished) return 10;
        if (mode == "update") {
            while (!File.Exists("runs") && timer.ElapsedMilliseconds < 12000) Thread.Sleep(10);
            return preparing ? 11 : 0;
        }
        if (!fits || !Fits()) return 17;
        if (!preparing || !done || !go.Enabled || go.Text != "Jugar") return 12;
        if (mode == "ok") return blurb.Text.Contains("como estaba previsto") ? 0 : 13;
        if (mode == "slow" && !blurb.Text.Contains("límite")) return 14;
        if (mode == "close" && !blurb.Text.Contains("cancelado")) return 16;
        return status.Text.Contains("pendiente") ? 0 : 15;
    }
}
'''

if __name__ == '__main__':
    unittest.main()
