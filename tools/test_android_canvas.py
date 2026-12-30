import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

from tools import android_canvas as canvas


class AndroidTemplateTest(unittest.TestCase):
    def test_notice_and_native_library_installed_together(self):
        with tempfile.TemporaryDirectory() as temp:
            project = Path(temp)
            path = project / 'android/build/libs/release/godot-lib.template_release.aar'
            path.parent.mkdir(parents=True)
            arm = canvas.ARM + canvas.LIB
            with zipfile.ZipFile(path, 'w') as archive:
                archive.writestr(arm, b'stock')
                archive.writestr('classes.jar', b'unchanged')
                archive.writestr(canvas.MI_ASSET, b'outdated')
            with patch.object(canvas, 'template', return_value=b'local'):
                canvas.prepare(project, 'unused')
                first = path.read_bytes()
                canvas.prepare(project, 'unused')
                self.assertEqual(first, path.read_bytes())
            with zipfile.ZipFile(path) as archive:
                self.assertEqual(archive.read(arm), b'local')
                self.assertEqual(archive.read('classes.jar'), b'unchanged')
                self.assertEqual(archive.namelist().count(canvas.MI_ASSET), 1)
                self.assertEqual(archive.read(canvas.MI_ASSET).decode(), canvas.MI_LICENSE.read_text('utf8'))


if __name__ == '__main__':
    unittest.main()
