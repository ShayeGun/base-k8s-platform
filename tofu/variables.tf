variable "postgres_host" {
  type    = string
  default = "127.0.0.1"
}

variable "postgres_port" {
  type    = number
  default = 5432
}

variable "postgres_admin_username" {
  type      = string
  sensitive = true
  default = ""
}

variable "postgres_admin_password" {
  type      = string
  sensitive = true
  default = ""
}

variable "postgres_admin_database" {
  type      = string
  sensitive = true
  default = ""
}

variable "keycloak_password" {
  type      = string
  sensitive = true
  default = ""
}

variable "keycloak_password_version" {
  type    = string
  default = "1"
}

variable "keycloak_url" {
  description = "Keycloak base URL used by the provider"
  type        = string
  default     = "http://127.0.0.1:8080"
}

variable "keycloak_bootstrap_admin_username" {
  description = "Bootstrap administrator username in the master realm"
  type        = string
  default     = "admin"
}

variable "keycloak_bootstrap_admin_password" {
  description = "Bootstrap administrator password in the master realm"
  type        = string
  sensitive   = true
  default     = ""
}

variable "keycloak_realm_name" {
  description = "Name of the realm managed by the Keycloak module"
  type        = string
  default     = "platform"
}

variable "keycloak_realm_display_name" {
  description = "Display name of the realm managed by the Keycloak module"
  type        = string
  default     = "Platform"
}

variable "keycloak_group_name" {
  description = "Name of the administrative group managed by the Keycloak module"
  type        = string
  default     = "admin"
}

variable "keycloak_role_name" {
  description = "Name of the administrative role managed by the Keycloak module"
  type        = string
  default     = "admin"
}

variable "keycloak_admin_username" {
  description = "Username of the administrative user managed by the Keycloak module"
  type        = string
  default     = "admin"
}

variable "keycloak_admin_password" {
  description = "Password of the administrative user managed by the Keycloak module"
  type        = string
  sensitive   = true
  default     = ""
}

variable "keycloak_admin_password_version" {
  description = "Increment this value whenever rotating the administrative user's password"
  type        = string
  default     = "1"
}

variable "keycloak_admin_email" {
  description = "Email address of the administrative user managed by the Keycloak module. It is marked verified and no email is sent"
  type        = string
  default     = "admin@example.com"
}

variable "keycloak_admin_first_name" {
  description = "First name of the administrative user managed by the Keycloak module"
  type        = string
  default     = "Admin"
}

variable "keycloak_admin_last_name" {
  description = "Last name of the administrative user managed by the Keycloak module"
  type        = string
  default     = "User"
}
