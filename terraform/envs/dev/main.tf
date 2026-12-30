module "stack" {
  source = "../../modules/three-tier"

  environment = "dev"
  web_port    = 8080
  db_password = var.db_password
}
