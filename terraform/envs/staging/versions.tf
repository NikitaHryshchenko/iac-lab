terraform {
  required_version = "~> 1.17"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.6.0"
    }
  }

  backend "pg" {
    schema_name = "env_staging"
  }
}

provider "docker" {
  host = var.docker_host
}
