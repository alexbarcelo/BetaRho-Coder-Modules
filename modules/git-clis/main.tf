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

variable "gh_version" {
  type        = string
  description = "GitHub CLI (gh) release to install, without the leading v."
  default     = "2.106.1"
}

variable "glab_version" {
  type        = string
  description = "GitLab CLI (glab) release to install, without the leading v."
  default     = "1.138.0"
}

resource "coder_script" "git_clis" {
  agent_id     = var.agent_id
  display_name = "GitHub & GitLab CLIs"
  icon         = "/icon/git.svg"
  run_on_start = true

  script = templatefile("${path.module}/install.sh", {
    gh_version   = var.gh_version
    glab_version = var.glab_version
  })
}
