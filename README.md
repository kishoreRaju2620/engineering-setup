# Engineering Setup

A small, re-runnable set of Bash scripts and a `Makefile` to bootstrap a fresh development machine, verify core tools (`git`, `python3`, `node`), configure Git cleanly, and practice every Track 1 Git/Linux/Python skill.

## Supported Environments

| Environment | Status | Package Manager |
| --- | --- | --- |
| Ubuntu / Debian / WSL2 | Full auto-install | `apt` |
| Fedora | Full auto-install | `dnf` |
| Arch Linux | Full auto-install | `pacman` |
| macOS (Homebrew) | Full auto-install | `brew` |
| Windows (Git Bash) | Check + `winget` where available | `winget` |

> **Tip for Windows users:** Run this repo inside **WSL (Ubuntu)** for full Linux and `make` support. Run `make check` first to audit your machine safely, and override defaults with `DEV_DIR`, `GIT_USER_NAME`, or `GIT_USER_EMAIL` when needed.

## Project Structure

```plaintext
Engineering-setup/
├── scripts/
│   ├── install-tools.sh   # OS check, tool install, ~/dev dir, version checks
│   ├── setup-git.sh       # Git user.name, user.email, and safe defaults
│   ├── setup-python.sh    # Python 3, pip, venv check (+ optional --create-venv)
│   └── debug-demo.py      # Environment check with pdb breakpoint (--debug)
├── .gitattributes         # Enforces LF line endings for shell/Python/Makefile
├── .gitignore             # Excludes OS junk, .venv, caches, and logs
├── Makefile               # Convenient entry points for running everything
└── README.md
```

## Quick Start

```bash
git clone https://github.com/<your-username>/engineering-setup.git
cd engineering-setup
make all
```

Or run each step individually:

```bash
make install    # Check OS, install missing tools, create ~/dev, verify versions
make check      # Dry audit only (no installs or folder creation)
make git        # Configure Git user.name, user.email, and defaults
make python     # Verify Python 3, pip, and venv readiness
make debug-py   # Run Python check stopped at breakpoint() for pdb practice
make lint       # Syntax-check Bash and Python scripts
```

If `make` is not installed (for example, plain Git Bash):

```bash
bash scripts/install-tools.sh
bash scripts/setup-git.sh
bash scripts/setup-python.sh
python scripts/debug-demo.py
```

## Track 1 Completion Checklist

Every Track 1 skill is built into or easy to practice directly on this repository:

- **Create a Git repository:** `git init -b main`
- **Create and switch branches:** `git checkout -b feat/your-feature` and `git checkout main`
- **Merge two branches:** `git merge --no-ff feat/your-feature`
- **Resolve a merge conflict:** Edit the same line on two branches, merge, remove `<<<<<<<` / `=======` / `>>>>>>>` markers, then `git add` and `git commit`
- **Use rebase safely:** On a local unpushed feature branch only, run `git rebase main`
- **Stash and restore changes:** `git stash push -m "wip"` -> switch branch -> `git stash pop`
- **Cherry-pick a commit:** `git cherry-pick <commit-hash>`
- **Recover a lost commit using reflog:** Run `git reflog`, locate the dropped hash, and restore with `git checkout -b recovered <hash>`
- **Linux file and process commands:**
  - Files: `ls -la`, `chmod +x scripts/*.sh`, `mkdir -p ~/dev`, `grep -rn "verify_version" scripts/`
  - Processes: `ps aux`, `top`, `sleep 60 &`, `jobs`, `kill %1`
- **Write a Bash script:** See `scripts/install-tools.sh`, `scripts/setup-git.sh`, and `scripts/setup-python.sh` (`set -euo pipefail`, functions, flags, exit codes)
- **Debug a Python program using breakpoints:** Run `python3 scripts/debug-demo.py --debug` and step through with `l`, `n`, `s`, `p tool`, `c`, `q`
- **Write a proper README:** This file

## Troubleshooting

- **Line ending errors (`bad interpreter: /usr/bin/env bash\r`):** `.gitattributes` enforces LF endings. If a file was saved with CRLF, run `dos2unix scripts/*.sh` or switch line endings to LF in your editor.
- **Missing `python3-venv` or `python3-pip` on Ubuntu/WSL:** Run `sudo apt-get install -y python3-venv python3-pip`.
- **Microsoft Store Python alias on Windows:** The scripts verify `python3 --version` instead of trusting `command -v python3` alone, and fall back to `python`.
- **GitHub Pull Request workflow:** Push your feature branch with `git push -u origin <branch>`, open a PR on GitHub against `main`, review your diff, and merge cleanly.

## Expected Output

```text
[INFO] Starting environment setup
[OK]   Detected OS: Ubuntu 24.04 LTS (package manager: apt)
[OK]   Git: git version 2.43.0
[OK]   Python: Python 3.12.3 (via python3)
[OK]   Node.js: v22.11.0
[SUCCESS] Environment setup checks passed.
```

## Pull Request Workflow

1. Create a feature branch: `git checkout -b feat/your-change`
2. Commit each completed feature separately.
3. Push your branch: `git push -u origin feat/your-change`
4. Open a Pull Request into `main` on GitHub and review the diff before merging.
