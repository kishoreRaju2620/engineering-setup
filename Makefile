.PHONY: help all install check git python debug-py lint

help:
	@echo "Engineering Setup - Available targets:"
	@echo "  make all       Run tool install, Git config, and Python checks"
	@echo "  make install   Check OS, install missing tools, create ~/dev, verify versions"
	@echo "  make check     Audit OS, tools, ~/dev, and versions without installing"
	@echo "  make git       Configure Git user.name, user.email, and defaults"
	@echo "  make python    Verify Python 3, pip, and venv availability"
	@echo "  make debug-py  Run Python environment check under pdb breakpoints"
	@echo "  make lint      Syntax-check all Bash and Python scripts"

all: install git python

install:
	@bash scripts/install-tools.sh

check:
	@bash scripts/install-tools.sh --check-only

git:
	@bash scripts/setup-git.sh

python:
	@bash scripts/setup-python.sh

debug-py:
	@if command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then \
		python3 scripts/debug-demo.py --debug; \
	else \
		python scripts/debug-demo.py --debug; \
	fi

lint:
	@bash -n scripts/install-tools.sh scripts/setup-git.sh scripts/setup-python.sh
	@if command -v python3 >/dev/null 2>&1 && python3 --version >/dev/null 2>&1; then \
		python3 -m py_compile scripts/debug-demo.py; \
	else \
		python -m py_compile scripts/debug-demo.py; \
	fi
	@echo "[OK] Syntax checks passed."
