variable "kubeconfig" {
  description = "Credentials of the cluster created by Ansible."
  type        = string
  default     = "../../.local/kubeconfig"
}

variable "tls_dir" {
  description = "Certificates created by Ansible."
  type        = string
  default     = "../../.local/tls"
}

variable "git_url" {
  description = "Repository that holds the desired state; public, so Flux needs no credential."
  type        = string
  default     = "https://github.com/ISlothI/open-notebook"
}

variable "git_branch" {
  type    = string
  default = "main"
}

variable "secret_revision" {
  description = "Raise it to generate and write new passwords (see the rotation runbook)."
  type        = number
  default     = 2
}

variable "preview_environment" {
  description = "Adds an environment for testing unreleased images; used by the clean-room workflow."
  type        = bool
  default     = false
}

variable "environments" {
  # Limits of all pods plus the extra pods of a release: api and web are updated by adding pods.
  description = "Isolated environments of the application, one namespace each."
  type = map(object({
    memory_limit = string
    cpu_limit    = string
  }))
  default = {
    staging = { memory_limit = "2Gi", cpu_limit = "4" }
    prod    = { memory_limit = "2304Mi", cpu_limit = "6" }
  }
}
