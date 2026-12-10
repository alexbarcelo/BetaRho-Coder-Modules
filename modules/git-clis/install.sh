#!/usr/bin/env bash
# Rendered by Terraform templatefile(): write shell variables as $VAR, or as $${VAR} where braces are needed.
set -euo pipefail

GH_VERSION="${gh_version}"
GLAB_VERSION="${glab_version}"
GH_MARKER=/usr/local/share/gh.version
GLAB_MARKER=/usr/local/share/glab.version

case "$(uname -m)" in
  x86_64) ARCH=amd64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

needs_install() {
  [ "$(cat "$1" 2>/dev/null || true)" != "$2" ]
}

if ! command -v curl >/dev/null &&
  { needs_install "$GH_MARKER" "$GH_VERSION" || needs_install "$GLAB_MARKER" "$GLAB_VERSION"; }; then
  sudo apt-get -o DPkg::Lock::Timeout=300 update -qq
  sudo apt-get -o DPkg::Lock::Timeout=300 install -y -qq ca-certificates curl
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if needs_install "$GH_MARKER" "$GH_VERSION"; then
  mkdir "$TMP/gh"
  curl -fsSL --retry 3 \
    "https://github.com/cli/cli/releases/download/v$GH_VERSION/gh_$${GH_VERSION}_linux_$ARCH.tar.gz" |
    tar -xz -C "$TMP/gh" --strip-components=1
  sudo install -m 0755 "$TMP/gh/bin/gh" /usr/local/bin/gh
  echo "$GH_VERSION" | sudo tee "$GH_MARKER" >/dev/null
fi

if needs_install "$GLAB_MARKER" "$GLAB_VERSION"; then
  mkdir "$TMP/glab"
  curl -fsSL --retry 3 \
    "https://gitlab.com/gitlab-org/cli/-/releases/v$GLAB_VERSION/downloads/glab_$${GLAB_VERSION}_linux_$ARCH.tar.gz" |
    tar -xz -C "$TMP/glab"
  sudo install -m 0755 "$TMP/glab/bin/glab" /usr/local/bin/glab
  echo "$GLAB_VERSION" | sudo tee "$GLAB_MARKER" >/dev/null
fi

# Tokens come from the environment, so clone and push over HTTPS rather than SSH (glab's default).
/usr/local/bin/glab config set --global git_protocol https

# Let plain git use the same tokens: each CLI becomes git's credential helper for its host and reads
# GH_TOKEN or GITLAB_TOKEN when git asks, so no token is stored. Without a token the helpers answer
# nothing, and git falls back to whatever else is configured (GIT_ASKPASS, a prompt).
if command -v git >/dev/null; then
  /usr/local/bin/gh auth setup-git --hostname github.com --force

  # glab has no setup-git; configure it the same way gh does: clear inherited helpers, then add glab.
  GITLAB_GIT_HOST="$${GITLAB_HOST:-gitlab.com}"
  GITLAB_GIT_HOST="$${GITLAB_GIT_HOST#*://}"
  GITLAB_GIT_HOST="$${GITLAB_GIT_HOST%%/*}"
  git config --global --unset-all "credential.https://$GITLAB_GIT_HOST.helper" || true
  git config --global --add "credential.https://$GITLAB_GIT_HOST.helper" ''
  git config --global --add "credential.https://$GITLAB_GIT_HOST.helper" '!/usr/local/bin/glab auth git-credential'
fi
