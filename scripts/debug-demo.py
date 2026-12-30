#!/usr/bin/env python3
"""Quick environment check script with an optional pdb breakpoint for debugging practice.

Usage:
    python3 scripts/debug-demo.py
    python3 scripts/debug-demo.py --debug

Common pdb commands once paused at breakpoint():
    l        list lines around the current statement
    n        execute current line and step to the next line
    s        step into a function call
    p <var>  print the value of a variable (for example: p tool, p path)
    c        continue running until the next breakpoint or exit
    q        quit the debugger
"""

from pathlib import Path
import platform
import shutil
import subprocess
import sys


def get_tool_version(cmd: str) -> str:
    """Return the first line of `<cmd> --version`, or empty string if unavailable."""
    if not shutil.which(cmd):
        return ""
    try:
        result = subprocess.run(
            [cmd, "--version"],
            capture_output=True,
            text=True,
            check=True,
        )
    except (OSError, subprocess.CalledProcessError):
        return ""
    output = result.stdout.strip() or result.stderr.strip()
    return output.splitlines()[0] if output else ""


def check_environment(dev_dir: Path, debug: bool = False) -> bool:
    """Verify OS, required CLI tools, and development directory."""
    tools = ("git", "node")
    all_ok = True

    print(f"OS:     {platform.system()} {platform.release()}")
    print(f"Python: {sys.version.split()[0]} ({sys.executable})")

    for tool in tools:
        if debug:
            breakpoint()  # Inspect `tool` and `all_ok` with: p tool / p all_ok
        version = get_tool_version(tool)
        if version:
            print(f"[OK]    {tool}: {version}")
        else:
            print(f"[FAIL]  {tool}: not found on PATH")
            all_ok = False

    if dev_dir.is_dir():
        print(f"[OK]    dev dir: {dev_dir}")
    else:
        print(f"[WARN]  dev dir missing: {dev_dir}")
        all_ok = False

    return all_ok


def main() -> int:
    debug = "--debug" in sys.argv[1:]
    dev_dir = Path.home() / "dev"
    ok = check_environment(dev_dir=dev_dir, debug=debug)
    print("\n[SUCCESS] Environment check passed." if ok else "\n[FAILURE] Environment check found missing items.")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
