variable "postgres_host" {
  type = string
  default = "127.0.0.1"
}

variable "postgres_port" {
  type    = number
  default = 5432
}

variable "postgres_admin_username" {
  type      = string
  sensitive = true
}

variable "postgres_admin_password" {
  type      = string
  sensitive = true
}

variable "postgres_admin_database" {
  type      = string
  sensitive = true
}

variable "keycloak_password" {
  type      = string
  sensitive = true
}

variable "keycloak_password_version" {
  type    = string
  default = "1"
}
