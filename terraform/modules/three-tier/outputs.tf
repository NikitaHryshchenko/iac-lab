output "web_url" {
  description = "Web tier URL"
  value       = "http://localhost:${var.web_port}"
}

output "containers" {
  description = "Container names by tier"
  value = {
    web = docker_container.web.name
    api = docker_container.api.name
    db  = docker_container.db.name
  }
}

output "networks" {
  description = "Network names"
  value       = [docker_network.frontend.name, docker_network.backend.name]
}
