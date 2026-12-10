# BetaRho Coder Modules

Shared Terraform modules for Coder templates.

## claude-acp

Installs `claude-agent-acp` and the `claude` CLI, and registers Claude Code in `~/.coder/acp`.

```hcl
module "claude_acp" {
  count    = data.coder_workspace.me.start_count
  source   = "git::https://github.com/alexbarcelo/betarho-coder-modules.git//modules/claude-acp"
  agent_id = coder_agent.main.id
}
```

| Variable      | Default   | Description               |
|---------------|-----------|---------------------------|
| `agent_id`    | required  | Coder agent to install on |
| `acp_version` | `0.115.1` | Release to install        |

Requirements: Debian or Ubuntu (glibc) image with passwordless sudo, x64 or arm64.

## git-clis

Installs the GitHub CLI (`gh`) and the GitLab CLI (`glab`) into `/usr/local/bin`. Both CLIs
authenticate with `GH_TOKEN` and `GITLAB_TOKEN` from the environment, so the module also:

- sets `glab`'s `git_protocol` to `https` (`gh` already defaults to it);
- makes `gh` and `glab` git's credential helpers for github.com and for GitLab (`GITLAB_HOST`, or
  gitlab.com), so plain `git clone`/`push` over HTTPS use the same tokens. Nothing is written to disk
  but the helper entries in `~/.gitconfig`; with no token set, git falls back to `GIT_ASKPASS` or a
  prompt. Skipped if `git` is not installed.

Don't set these tokens from Coder external auth for a host that external auth already handles: the
helper answers before Coder's `GIT_ASKPASS`, and an expired token then fails instead of refreshing.

```hcl
module "git_clis" {
  count    = data.coder_workspace.me.start_count
  source   = "git::https://github.com/alexbarcelo/betarho-coder-modules.git//modules/git-clis"
  agent_id = coder_agent.main.id
}
```

| Variable       | Default   | Description                |
|----------------|-----------|----------------------------|
| `agent_id`     | required  | Coder agent to install on  |
| `gh_version`   | `2.106.1` | GitHub CLI release         |
| `glab_version` | `1.138.0` | GitLab CLI release         |

Requirements: Debian or Ubuntu image with passwordless sudo, x64 or arm64.

## mise

Installs [mise](https://mise.jdx.dev/) into `/usr/local/bin` and sets it up for every process in the
workspace:

- interactive bash and zsh shells run `mise activate`;
- everything else the agent starts (ACP agents, scripts, IDE servers, non-interactive SSH) gets
  `~/.local/share/mise/shims` on `PATH`, through a `coder_env`;
- mise reads `GH_TOKEN` for GitHub API calls (it only looks for `GITHUB_TOKEN` by itself), so tool
  downloads don't hit GitHub's anonymous rate limit. `GITLAB_TOKEN` mise already reads.

Shims don't set a project's `[env]` variables or run its hooks, and they fail in a project whose
mise config isn't trusted: trust the repository when you clone it (see below).

```hcl
module "mise" {
  count    = data.coder_workspace.me.start_count
  source   = "git::https://github.com/alexbarcelo/betarho-coder-modules.git//modules/mise"
  agent_id = coder_agent.main.id
}
```

| Variable       | Default     | Description               |
|----------------|-------------|---------------------------|
| `agent_id`     | required    | Coder agent to install on |
| `mise_version` | `2026.12.6` | mise release              |

Requirements: Linux image with passwordless sudo, x64 or arm64. If the template sets `PATH` in
`coder_agent.env`, add the shims directory there instead: `coder_env` can't override it.

## Cloning a repository after these modules

Coder starts every script at once, so Coder's
[git-clone](https://registry.coder.com/modules/git-clone) module would race these ones. Order
it with `coder_script_order` (Coder v2.39+, provider v2.20+; older versions ignore the rule):

```hcl
module "git_clone" {
  count    = data.coder_workspace.me.start_count
  source   = "registry.coder.com/coder/git-clone/coder"
  version  = "2.0.5"
  agent_id = coder_agent.main.id
  url      = data.coder_parameter.repo_url.value

  # Runs in the repository on every start: trust its mise config, install its tools.
  post_clone_script = <<-EOT
    #!/usr/bin/env bash
    set -euo pipefail
    mise trust
    mise install
  EOT
}

data "coder_script_order" "startup" {
  rule {
    phase = "start"
    run   = ["module.git_clone"]
    after = ["module.git_clis", "module.mise"]
  }
}
```
