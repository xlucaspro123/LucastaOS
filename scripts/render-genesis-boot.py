#!/usr/bin/env python3
"""Offline renderer for an authorized local copy of hand.py and its reference."""
import argparse
import os
import runpy
import shutil
import sys
import tempfile
from pathlib import Path

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("script", type=Path)
    parser.add_argument("reference", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    output = args.output.resolve()
    if output.exists():
        raise SystemExit("Refusing to overwrite output")
    if not args.script.is_file() or not args.reference.is_file():
        raise SystemExit("Both hand.py and creation_ref.png are required")
    os.environ["SDL_VIDEODRIVER"] = "dummy"
    os.environ["SDL_AUDIODRIVER"] = "dummy"
    os.environ["OPENBLAS_NUM_THREADS"] = "1"
    from PIL import Image
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        shutil.copyfile(args.script, root / "hand.py")
        shutil.copyfile(args.reference, root / "creation_ref.png")
        old = sys.argv
        try:
            sys.argv = [str(root / "hand.py")]
            ns = runpy.run_path(str(root / "hand.py"), run_name="genesis_offline")
        finally:
            sys.argv = old
        pg = ns["pygame"]
        state = ns["State"]()
        frames = []
        count = 300
        try:
            for i in range(count):
                ns["draw"](i / count * ns["duration"], state)
                frame = Image.frombytes("RGB", ns["screen"].get_size(), pg.image.tostring(ns["screen"], "RGB"))
                frames.append(frame.quantize(colors=256))
            output.parent.mkdir(parents=True, exist_ok=True)
            dest = root / "genesis.gif"
            frames[0].save(dest, save_all=True, append_images=frames[1:], duration=50, loop=0, optimize=True)
            with Image.open(dest) as gif:
                total = 0
                for i in range(gif.n_frames):
                    gif.seek(i)
                    total += gif.info.get("duration", 0)
                if total != 15000:
                    raise RuntimeError(f"Unexpected duration: {total} ms")
            shutil.copyfile(dest, output)
        finally:
            pg.quit()
    print(f"Rendered {output} (15 seconds)")

if __name__ == "__main__":
    main()
