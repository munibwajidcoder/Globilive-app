import os
import sys
import xml.etree.ElementTree as ET

root_dir = r"e:/globilive/assets"
errors = []
for dirpath, dirnames, filenames in os.walk(root_dir):
    for fname in filenames:
        if fname.lower().endswith('.svg'):
            path = os.path.join(dirpath, fname)
            try:
                ET.parse(path)
            except ET.ParseError as e:
                errors.append((path, str(e)))

if errors:
    for p, e in errors:
        print(f"ERROR::{p}::{e}")
    sys.exit(1)
else:
    print("OK: all SVG files parsed successfully")
