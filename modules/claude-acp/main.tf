terraform {
  required_providers {
    coder = {
      source = "coder/coder"
    }
  }
}

variable "agent_id" {
  type        = string
  description = "ID of the Coder agent to install into."
}

variable "acp_version" {
  type        = string
  description = "claude-agent-acp release to install, without the leading v."
  default     = "0.115.1"
}

resource "coder_script" "claude_acp" {
  agent_id     = var.agent_id
  display_name = "Claude Code (ACP)"
  icon         = "/icon/claude.svg"
  run_on_start = true

  script = templatefile("${path.module}/install.sh", {
    acp_version = var.acp_version
  })
}
