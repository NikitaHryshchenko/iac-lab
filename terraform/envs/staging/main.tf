module "stack" {
  source = "../../modules/three-tier"

  environment = "staging"
  web_port    = 8081
  db_password = var.db_password
}
