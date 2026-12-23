#!/usr/bin/env python3
import csv
import sys
import subprocess
import shutil

def copy_to_clipboard(text: str) -> bool:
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

def main():
    if len(sys.argv) < 2:
        print("usage: snippet_fzf.py <csv_file>", file=sys.stderr)
        sys.exit(1)

    csv_path = sys.argv[1]
    with open(csv_path, newline="", encoding="utf-8") as f:
        reader = csv.reader(f)
        header = next(reader, None)
        if not header:
            print("empty csv", file=sys.stderr)
            sys.exit(1)
        rows = [r for r in reader if r and any(c.strip() for c in r)]

    # 每一行用 " | " 拼接，方便 fzf 展示
    display_lines = [" | ".join(r) for r in rows]
    header_line = " | ".join(header)

    fzf = subprocess.run(
        [
            "fzf",
            "--header", header_line,
            "--delimiter", "|",
            "--prompt", "> ",
            "--height", "40%",
            "--layout", "reverse",
        ],
        input="\n".join(display_lines).encode(),
        stdout=subprocess.PIPE,
    )

    if fzf.returncode != 0:
        sys.exit(0)  # 用户取消

    selected = fzf.stdout.decode().strip()
    if not selected:
        sys.exit(0)

    # 取最后一列作为 command（按 " | " 分割）
    parts = [p.strip() for p in selected.split("|")]
    command = parts[-1] if parts else selected

    if copy_to_clipboard(command):
        print(f"Copied: {command}")
    else:
        print("No clipboard tool found (wl-copy/xclip/xsel). Command:", command)

if __name__ == "__main__":
    main()
