output "realm_id" {
  description = "Internal ID of the created Keycloak realm"
  value       = keycloak_realm.this.id
}

output "realm_name" {
  description = "Name of the created Keycloak realm"
  value       = keycloak_realm.this.realm
}

output "group_id" {
  description = "ID of the administrative group"
  value       = keycloak_group.admin.id
}

output "role_id" {
  description = "ID of the administrative role"
  value       = keycloak_role.admin.id
}

output "admin_user_id" {
  description = "ID of the administrative user"
  value       = keycloak_user.admin.id
}

output "admin_username" {
  description = "Username of the administrative user"
  value       = keycloak_user.admin.username
}
