provider "postgresql" {
  host     = var.postgres_host
  port     = var.postgres_port
  database = var.postgres_admin_database

  username = var.postgres_admin_username
  password = var.postgres_admin_password

  sslmode   = "disable"
  superuser = true
}
