#!/usr/bin/env bash
# Rendered by Terraform templatefile(): write shell variables as $VAR, or as $${VAR} where braces are needed.
set -euo pipefail

VERSION="${mise_version}"
MARKER=/usr/local/share/mise.version

if [ "$(cat "$MARKER" 2>/dev/null || true)" != "$VERSION" ]; then
  if ! command -v curl >/dev/null; then
    sudo apt-get -o DPkg::Lock::Timeout=300 update -qq
    sudo apt-get -o DPkg::Lock::Timeout=300 install -y -qq ca-certificates curl
  fi

  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT

  # Run the official installer as the user into a temporary path, then install system-wide.
  curl -fsSL --retry 3 https://mise.run |
    MISE_VERSION="v$VERSION" MISE_INSTALL_PATH="$TMP/mise" MISE_INSTALL_HELP=0 sh
  sudo install -m 0755 "$TMP/mise" /usr/local/bin/mise
  echo "$VERSION" | sudo tee "$MARKER" >/dev/null
fi

# Activate mise in interactive shells (each line is added only once).
grep -qs 'mise activate bash' ~/.bashrc || echo 'eval "$(mise activate bash)"' >> ~/.bashrc
if command -v zsh >/dev/null; then
  ZSHRC="$${ZDOTDIR:-$HOME}/.zshrc"
  grep -qs 'mise activate zsh' "$ZSHRC" || echo 'eval "$(mise activate zsh)"' >> "$ZSHRC"
fi

# mise reads GITHUB_TOKEN but not GH_TOKEN. Hand it GH_TOKEN when it needs one (nothing is stored);
# with no GH_TOKEN the command prints nothing and mise goes on without a token.
/usr/local/bin/mise settings set github.credential_command "printenv GH_TOKEN"
