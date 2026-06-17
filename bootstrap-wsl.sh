#!/usr/bin/env bash
# One-time setup of an Ansible control node inside WSL (Ubuntu/Debian).
# Run from this project folder in a WSL shell:  bash bootstrap-wsl.sh
set -euo pipefail

echo "==> Installing system packages (python3, pip, make)"
sudo apt-get update -y
sudo apt-get install -y python3 python3-pip python3-venv make

echo "==> Creating a Python virtualenv (.venv) and installing Ansible + tooling"
python3 -m venv .venv
# shellcheck disable=SC1091
source .venv/bin/activate
pip install --upgrade pip
pip install ansible pan-os-python ansible-lint

echo "==> Installing the PAN-OS collection"
ansible-galaxy collection install -r requirements.yml

echo
echo "Done. Each new shell, activate the env first:"
echo "    source .venv/bin/activate"
echo "Then validate offline:"
echo "    make validate"
