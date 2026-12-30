module "stack" {
  source = "../../modules/three-tier"

  environment = "prod"
  web_port    = 8082
  db_password = var.db_password
}
