#!/usr/bin/env bash
# Installs the `learn` command: link ~/.local/bin/learn -> this folder. No sudo needed.
set -euo pipefail
dir=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)
mkdir -p "$HOME/.local/bin"
chmod +x "$dir/learn"
ln -sf "$dir/learn" "$HOME/.local/bin/learn"
echo "✔ learn įdiegta."
case ":$PATH:" in
	*":$HOME/.local/bin:"*) echo "Pradėk: learn" ;;
	*) echo "Įvesk vieną kartą: source ~/.profile   (tada: learn)" ;;
esac
