variable "database_name" {
  description = "Keycloak PostgreSQL database name"
  type        = string
  default     = "keycloak"
}

variable "username" {
  description = "Keycloak PostgreSQL username"
  type        = string
  default     = "keycloak"
}

variable "password" {
  description = "Keycloak PostgreSQL password"
  type        = string
  sensitive   = true
}

variable "password_version" {
  description = "Increment this value whenever rotating the password"
  type        = string
  default     = "1"
}

variable "database_host" {
  type = string
}

variable "database_port" {
  type    = number
  default = 5432
}
