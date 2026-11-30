output "database_name" {
  value = postgresql_database.keycloak.name
}

output "username" {
  value = postgresql_role.keycloak.name
}

output "schema" {
  value = postgresql_schema.keycloak.name
}

output "jdbc_url" {
  description = "PostgreSQL JDBC URL for Keycloak"

  value = "jdbc:postgresql://${var.database_host}:${var.database_port}/${postgresql_database.keycloak.name}"
}
