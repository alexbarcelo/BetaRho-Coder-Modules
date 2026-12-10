# BetaRho Coder Modules

Shared Terraform modules for Coder templates.

## claude-acp

Installs `claude-agent-acp` and the `claude` CLI, and registers Claude Code in `~/.coder/acp`.

```hcl
module "claude_acp" {
  count    = data.coder_workspace.me.start_count
  source   = "git::https://github.com/alexbarcelo/betarho-coder-modules.git//modules/claude-acp?ref=v1.0.0"
  agent_id = coder_agent.main.id
}
```

| Variable      | Default   | Description               |
|---------------|-----------|---------------------------|
| `agent_id`    | required  | Coder agent to install on |
| `acp_version` | `0.115.1` | Release to install        |

Requirements: Debian or Ubuntu (glibc) image with passwordless sudo, x64 or arm64.

## git-clis

Installs the GitHub CLI (`gh`) and the GitLab CLI (`glab`) into `/usr/local/bin`.

```hcl
module "git_clis" {
  count    = data.coder_workspace.me.start_count
  source   = "git::https://github.com/alexbarcelo/betarho-coder-modules.git//modules/git-clis?ref=v1.0.0"
  agent_id = coder_agent.main.id
}
```

| Variable       | Default   | Description                |
|----------------|-----------|----------------------------|
| `agent_id`     | required  | Coder agent to install on  |
| `gh_version`   | `2.106.1` | GitHub CLI release         |
| `glab_version` | `1.138.0` | GitLab CLI release         |

Requirements: Debian or Ubuntu image with passwordless sudo, x64 or arm64.
