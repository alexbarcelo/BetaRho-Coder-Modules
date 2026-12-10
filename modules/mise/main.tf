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

variable "mise_version" {
  type        = string
  description = "mise release to install, without the leading v."
  default     = "2026.12.6"
}

resource "coder_script" "mise" {
  agent_id     = var.agent_id
  display_name = "mise"
  run_on_start = true

  script = templatefile("${path.module}/install.sh", {
    mise_version = var.mise_version
  })
}

# Interactive shells get mise through `mise activate`; everything else the agent starts (ACP agents,
# scripts, IDE servers, non-interactive SSH) finds mise tools through the shims. The agent expands
# $HOME and $PATH when it starts.
resource "coder_env" "mise_shims" {
  agent_id = var.agent_id
  name     = "PATH"
  value    = "$HOME/.local/share/mise/shims:$PATH"
}
