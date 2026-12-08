# BetaRho Coder Modules

Shared Terraform modules for Coder templates.

## claude-acp

Installs `claude-agent-acp` and the `claude` CLI, and registers Claude Code in `~/.coder/acp`.

```hcl
module "claude_acp" {
  count    = data.coder_workspace.me.start_count
  source   = "git::https://github.com/YOUR_USER/coder-modules.git//modules/claude-acp?ref=v1.0.0"
  agent_id = coder_agent.main.id
}
```

| Variable      | Default   | Description               |
|---------------|-----------|---------------------------|
| `agent_id`    | required  | Coder agent to install on |
| `acp_version` | `0.115.1` | Release to install        |

Requirements: Debian or Ubuntu (glibc) image with passwordless sudo, x64 or arm64.
