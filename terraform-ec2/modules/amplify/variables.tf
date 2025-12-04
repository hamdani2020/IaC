variable "app_name" {
  description = "Amplify app name"
  type        = string
  default     = "winno8-frontend"
}

variable "repository_url" {
  description = "Git repository URL (e.g., https://github.com/username/repo)"
  type        = string
}

variable "access_token" {
  description = "Git access token for repository access"
  type        = string
  sensitive   = true
}

variable "branch_name" {
  description = "Git branch to deploy"
  type        = string
  default     = "main"
}

variable "environment_variables" {
  description = "Environment variables for build process"
  type        = map(string)
  default     = {}
}

variable "custom_domain" {
  description = "Custom domain name for Amplify app (optional)"
  type        = string
  default     = ""
}

variable "enable_auto_branch_creation" {
  description = "Enable automatic branch creation for new branches"
  type        = bool
  default     = false
}

variable "enable_branch_auto_build" {
  description = "Enable automatic builds on push"
  type        = bool
  default     = true
}

variable "enable_branch_auto_deletion" {
  description = "Enable automatic branch deletion when branch is deleted from repository"
  type        = bool
  default     = false
}

variable "framework" {
  description = "Framework for the Amplify app"
  type        = string
  default     = "React"
}

variable "platform" {
  description = "Platform for the Amplify app"
  type        = string
  default     = "WEB"
}

variable "tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}
