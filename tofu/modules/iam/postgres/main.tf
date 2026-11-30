resource "postgresql_role" "keycloak" {
  name  = var.username
  login = true

  password_wo         = var.password
  password_wo_version = var.password_version

  superuser       = false
  create_database = false
  create_role     = false
  inherit         = true

  search_path = ["public"]
}

resource "postgresql_database" "keycloak" {
  name              = var.database_name
  owner             = postgresql_role.keycloak.name
  encoding          = "UTF8"
  allow_connections = true
}

resource "postgresql_schema" "keycloak" {
  name     = "public"
  database = postgresql_database.keycloak.name
  owner    = postgresql_role.keycloak.name
}

resource "postgresql_grant" "keycloak_database" {
  database    = postgresql_database.keycloak.name
  role        = postgresql_role.keycloak.name
  object_type = "database"
  privileges  = ["ALL"]
}

resource "postgresql_grant" "keycloak_schema" {
  database    = postgresql_database.keycloak.name
  role        = postgresql_role.keycloak.name
  schema      = postgresql_schema.keycloak.name
  object_type = "schema"
  privileges  = ["ALL"]
}
