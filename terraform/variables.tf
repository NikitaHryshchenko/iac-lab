variable "docker_host" {
  description = "Docker API address (default: Docker Desktop on Windows)"
  type        = string
  default     = "npipe:////.//pipe//docker_engine"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "web_port" {
  description = "Host port for the web tier"
  type        = number
  default     = 8080

  validation {
    condition     = var.web_port >= 1024 && var.web_port <= 65535
    error_message = "web_port must be between 1024 and 65535."
  }
}

variable "api_image" {
  description = "API image that listens on port 80"
  type        = string
  default     = "traefik/whoami:v1.11.0"
}

variable "db_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 16
    error_message = "db_password must be at least 16 characters."
  }
}
