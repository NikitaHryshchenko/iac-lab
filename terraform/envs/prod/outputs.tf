output "web_url" {
  description = "Web tier URL"
  value       = module.stack.web_url
}

output "containers" {
  description = "Container names by tier"
  value       = module.stack.containers
}

output "networks" {
  description = "Network names"
  value       = module.stack.networks
}
