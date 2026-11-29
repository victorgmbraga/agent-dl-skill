#!/usr/bin/env bash
# Instala o comando vps-download e publica esta skill para os agentes da VPS.
# Rode de novo depois de editar o SKILL.md ou o script.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

chmod 755 "$SRC/scripts/vps-download" "$SRC/install.sh"
mkdir -p "$HOME/.local/bin"
ln -sfn "$SRC/scripts/vps-download" "$HOME/.local/bin/vps-download"
echo "comando: $HOME/.local/bin/vps-download -> $SRC/scripts/vps-download"

# Pi (e quem segue o padrão ~/.agents) lê ~/.agents/skills, que aponta para esta pasta.
agents_dir="$HOME/.agents/skills/vps-download"
if [ "$(cd "$agents_dir" 2>/dev/null && pwd -P)" != "$SRC" ]; then
  if [ -e "$agents_dir" ] && [ ! -L "$agents_dir" ]; then
    echo "aviso: $agents_dir já existe e não é um link; deixei como está" >&2
  else
    mkdir -p "$HOME/.agents/skills"
    ln -sfn "$SRC" "$agents_dir"
  fi
fi

# Os demais agentes leem skills de pastas próprias e recebem uma cópia do SKILL.md.
publish() {
  local dir="$1/vps-download"
  mkdir -p "$dir"
  awk -v src="$SRC" '
    NR == 1 && $0 == "---" { fm = 1; print; next }
    fm && $0 == "---" {
      print
      print ""
      print "<!-- Cópia gerada por " src "/install.sh. Edite o original em " src "/SKILL.md e rode o install.sh de novo. -->"
      fm = 0
      next
    }
    { print }
  ' "$SRC/SKILL.md" > "$dir/SKILL.md"
  echo "skill para $2: $dir/SKILL.md"
}

if [ -d "$HOME/.claude" ]; then publish "$HOME/.claude/skills" "Claude Code e OpenCode"; fi
if [ -d "$HOME/.codex" ]; then publish "$HOME/.codex/skills" "Codex"; fi
if [ -d "$HOME/.gemini/config" ]; then publish "$HOME/.gemini/config/skills" "Antigravity"; fi
echo "skill para Pi: $agents_dir -> $SRC"

# Retoma sozinho os downloads interrompidos quando a VPS reinicia.
if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
  unit_dir="$HOME/.config/systemd/user"
  mkdir -p "$unit_dir"
  cat > "$unit_dir/vps-download-resume.service" <<EOF
[Unit]
Description=Retoma os downloads do vps-download interrompidos (por exemplo, depois de reiniciar a VPS)

[Service]
Type=oneshot
ExecStartPre=/bin/sleep 20
ExecStart=$HOME/.local/bin/vps-download resume --all

[Install]
WantedBy=default.target
EOF
  systemctl --user daemon-reload
  systemctl --user enable vps-download-resume.service >/dev/null 2>&1
  echo "retomada automática ao reiniciar: vps-download-resume.service (habilitado)"
fi
