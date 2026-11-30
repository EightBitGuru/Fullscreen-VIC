#!/usr/bin/env python3
r"""Build Full Screen Text, Full Screen Bitmap and the disk image that holds them both.

    python build.py                # builds fst.prg, fsb.prg (with their .vs symbol files) and FULLSCRN.d64 in this folder

Set the KICKASS environment variable if KickAss.jar is somewhere else.
"""
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
KICK = os.environ.get("KICKASS", r"C:\6502\Tools\KickAssembler-5.25\KickAss.jar")


def main():
    for source, extra in (("fst.asm", ["-vicesymbols"]), ("fsb.asm", ["-vicesymbols"]), ("fullscrn.asm", [])):
        r = subprocess.run(["java", "-jar", KICK, source] + extra, cwd=HERE, capture_output=True, text=True)
        if r.returncode:
            print(r.stdout + r.stderr)
            return 1
        report = r.stdout.split("Output pass")[-1]
        print(f"{source}:" + "".join("\n    " + line.strip() for line in report.splitlines() if line.strip()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
