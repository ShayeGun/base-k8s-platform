resource "keycloak_realm" "this" {
  realm        = var.realm_name
  enabled      = true
  display_name = var.realm_display_name
}

resource "keycloak_group" "admin" {
  realm_id = keycloak_realm.this.id
  name     = var.group_name
}

data "keycloak_openid_client" "realm_management" {
  realm_id  = keycloak_realm.this.id
  client_id = "realm-management"
}

data "keycloak_role" "realm_admin" {
  realm_id  = keycloak_realm.this.id
  client_id = data.keycloak_openid_client.realm_management.id
  name      = "realm-admin"
}

resource "keycloak_role" "admin" {
  realm_id        = keycloak_realm.this.id
  name            = var.role_name
  description     = "Administrative role composed of the built-in realm-admin role"
  composite_roles = [data.keycloak_role.realm_admin.id]
}

resource "keycloak_group_roles" "admin" {
  realm_id = keycloak_realm.this.id
  group_id = keycloak_group.admin.id
  role_ids = [keycloak_role.admin.id]
}

resource "keycloak_user" "admin" {
  realm_id = keycloak_realm.this.id
  username = var.admin_username
  enabled  = true

  email      = var.admin_email
  first_name = var.admin_first_name
  last_name  = var.admin_last_name

  email_verified = true

  initial_password {
    value_wo         = var.admin_password
    value_wo_version = var.admin_password_version
    temporary        = false
  }
}

resource "keycloak_user_groups" "admin" {
  realm_id  = keycloak_realm.this.id
  user_id   = keycloak_user.admin.id
  group_ids = [keycloak_group.admin.id]
}
