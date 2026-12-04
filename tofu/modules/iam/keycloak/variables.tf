variable "realm_name" {
  description = "Name of the Keycloak realm to create"
  type        = string
  default     = "platform"
}

variable "realm_display_name" {
  description = "Display name of the Keycloak realm"
  type        = string
  default     = "Platform"
}

variable "group_name" {
  description = "Name of the administrative group"
  type        = string
  default     = "admin"
}

variable "role_name" {
  description = "Name of the administrative role"
  type        = string
  default     = "admin"
}

variable "admin_username" {
  description = "Username of the administrative user"
  type        = string
  default     = "admin"
}

variable "admin_password" {
  description = "Password of the administrative user"
  type        = string
  sensitive   = true
}

variable "admin_password_version" {
  description = "Increment this value whenever rotating the administrative user's password"
  type        = string
  default     = "1"
}

variable "admin_email" {
  description = "Email address of the administrative user. Keycloak's default user profile requires one; it is marked verified and no email is sent"
  type        = string
  default     = "admin@example.com"
}

variable "admin_first_name" {
  description = "First name of the administrative user"
  type        = string
  default     = "Admin"
}

variable "admin_last_name" {
  description = "Last name of the administrative user"
  type        = string
  default     = "User"
}
