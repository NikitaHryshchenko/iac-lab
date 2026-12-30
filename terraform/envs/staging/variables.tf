variable "docker_host" {
  description = "Docker API address"
  type        = string
  default     = "npipe:////.//pipe//docker_engine"
}

variable "db_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
}
