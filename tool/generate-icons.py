#!/usr/bin/env python3
# Renders the Carbonado logo SVG into the PNG files used by the apps.
# Requires: python3-gi, gir1.2-rsvg-2.0, python3-pil
# Usage: ./tool/generate-icons.py

import io
import re
from pathlib import Path

import gi

gi.require_version('Rsvg', '2.0')
from gi.repository import Rsvg
from PIL import Image

root = Path(__file__).resolve().parent.parent
logo_dir = root / 'assets' / 'logo'
svg_text = (logo_dir / 'carbonado.svg').read_text()

windows_icon_sizes = [16, 24, 32, 48, 64, 128, 256]
windows_icon_path = root / 'carbonado_gui' / 'windows' / 'runner' / 'resources' / 'app_icon.ico'
windows_icon_view_box = '56 36 400 400'
msix_logo_size = 512
msix_logo_path = windows_icon_path.with_name('app_logo.png')
login_size = 64
login_dir = root / 'carbonado_gui' / 'assets' / 'logo'


def render(size, view_box=None):
    sized = re.sub(r'width="\d+" height="\d+"', f'width="{size}" height="{size}"', svg_text, count=1)
    if view_box:
        sized = re.sub(r'viewBox="[^"]*"', f'viewBox="{view_box}"', sized, count=1)
    handle = Rsvg.Handle.new_from_data(sized.encode())
    _, data = handle.get_pixbuf().save_to_bufferv('png', [], [])
    return Image.open(io.BytesIO(data)).convert('RGBA')


render(max(windows_icon_sizes), windows_icon_view_box).save(windows_icon_path, sizes=[(size, size) for size in windows_icon_sizes])
render(msix_logo_size, windows_icon_view_box).save(msix_logo_path)

(login_dir / '2.0x').mkdir(parents=True, exist_ok=True)
render(login_size).save(login_dir / 'carbonado.png')
render(login_size * 2).save(login_dir / '2.0x' / 'carbonado.png')

print(f'Icons written to {windows_icon_path.parent.relative_to(root)} and {login_dir.relative_to(root)}')
