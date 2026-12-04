provider "postgresql" {
  host     = var.postgres_host
  port     = var.postgres_port
  database = var.postgres_admin_database

  username = var.postgres_admin_username
  password = var.postgres_admin_password

  sslmode   = "disable"
  superuser = true
}

provider "keycloak" {
  url       = var.keycloak_url
  client_id = "admin-cli"
  realm     = "master"

  username = var.keycloak_bootstrap_admin_username
  password = var.keycloak_bootstrap_admin_password

  client_timeout = 60
}
