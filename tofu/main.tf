module "keycloak_postgres" {
  source = "./modules/iam/postgres"

  database_name = "keycloak"
  username      = "keycloak"

  password         = var.keycloak_password
  password_version = var.keycloak_password_version

  database_host = var.postgres_host
  database_port = var.postgres_port
}
