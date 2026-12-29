#!/usr/bin/env python
import csv
import sys
import os
import subprocess
import shutil


def copy_to_clipboard(text: str) -> bool:
    if sys.platform.startswith("cygwin") or os.path.exists("/dev/clipboard"):
        try:
            with open("/dev/clipboard", "w", encoding="utf-8") as f:
                f.write(text)
            return True
        except OSError:
            pass
    if shutil.which("wl-copy"):
        subprocess.run(["wl-copy"], input=text.encode(), check=False)
        return True
    if shutil.which("xclip"):
        subprocess.run(["xclip", "-selection", "clipboard"], input=text.encode(), check=False)
        return True
    if shutil.which("xsel"):
        subprocess.run(["xsel", "--clipboard", "--input"], input=text.encode(), check=False)
        return True
    return False
    
def read_csv_with_header(path: str) -> tuple[list[str], list[list[str]]]:
    with open(path, newline="", encoding="utf-8") as f:
        reader = csv.reader(f)
        header = next(reader, None)
        if not header:
            raise ValueError(f"empty csv: {path}")
        rows = [r for r in reader if r and any(c.strip() for c in r)]
    return header, rows


    
