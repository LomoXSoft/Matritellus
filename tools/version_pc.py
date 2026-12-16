"""Display the project's version on PC. MATRI_RC=1 labels a candidate RC1."""
import os
from pathlib import Path
import re


def version_label():
    project = Path(__file__).resolve().parents[1] / 'godot/project.godot'
    version = re.search(r'^config/version="(\d+\.\d+\.\d+)"$', project.read_text('utf8'), re.M)
    rc = os.environ.get('MATRI_RC', '')
    if not version or (rc and not re.fullmatch(r'[1-9]\d*', rc)):
        raise ValueError('Check config/version or MATRI_RC')
    return version[1] + (' RC' + rc if rc else '')
