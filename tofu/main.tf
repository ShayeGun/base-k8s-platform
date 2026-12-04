module "keycloak_postgres" {
  source = "./modules/iam/postgres"

  database_name = "keycloak"
  username      = "keycloak"

  password         = var.keycloak_password
  password_version = var.keycloak_password_version

  database_host = var.postgres_host
  database_port = var.postgres_port
}

module "keycloak" {
  source = "./modules/iam/keycloak"

  realm_name         = var.keycloak_realm_name
  realm_display_name = var.keycloak_realm_display_name

  group_name = var.keycloak_group_name
  role_name  = var.keycloak_role_name

  admin_username         = var.keycloak_admin_username
  admin_password         = var.keycloak_admin_password
  admin_password_version = var.keycloak_admin_password_version
  admin_email            = var.keycloak_admin_email
  admin_first_name       = var.keycloak_admin_first_name
  admin_last_name        = var.keycloak_admin_last_name
}
