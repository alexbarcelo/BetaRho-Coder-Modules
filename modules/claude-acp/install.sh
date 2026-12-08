#!/usr/bin/env bash
# Rendered by Terraform templatefile(): write shell variables as $VAR, without braces.
set -euo pipefail

VERSION="${acp_version}"
MARKER=/usr/local/share/claude-agent-acp.version

case "$(uname -m)" in
  x86_64) ARCH=x64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

if [ "$(cat "$MARKER" 2>/dev/null || true)" != "$VERSION" ]; then
  if ! command -v curl >/dev/null; then
    sudo apt-get -o DPkg::Lock::Timeout=300 update -qq
    sudo apt-get -o DPkg::Lock::Timeout=300 install -y -qq ca-certificates curl
  fi

  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT

  curl -fsSL --retry 3 -o "$TMP/acp.tar.gz" \
    "https://github.com/agentclientprotocol/claude-agent-acp/releases/download/v$VERSION/claude-agent-acp-linux-$ARCH.tar.gz"
  tar -xzf "$TMP/acp.tar.gz" -C "$TMP"
  sudo install -m 0755 "$TMP/claude-agent-acp" "$TMP/claude" /usr/local/bin/
  echo "$VERSION" | sudo tee "$MARKER" >/dev/null
fi

mkdir -p "$HOME/.coder/acp"
cat >"$HOME/.coder/acp/claude.json" <<'JSON'
{
  "display_name": "Claude Code",
  "command": "claude-agent-acp"
}
JSON
