terraform {
  required_version = "~> 1.17"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.6.0"
    }
  }

  # адреса бази береться зі змінної PG_CONN_STR
  backend "pg" {}
}

provider "docker" {
  host = var.docker_host
}
