variable "cc_api_url" {
  description = "ClusterControl RPC/API URL on cc-controller"
  type        = string
  default     = "https://localhost:9501/v2"
}

variable "cc_api_user" {
  description = "ClusterControl API username"
  type        = string
  default     = "admin"
}

variable "cc_api_user_password" {
  description = "ClusterControl API user password"
  type        = string
  sensitive   = true
}

variable "db_admin_user_password" {
  description = "PostgreSQL admin (postgres) user password"
  type        = string
  sensitive   = true
}

variable "db_version" {
  description = "PostgreSQL major version"
  type        = string
  default     = "17"
}

variable "ssh_user" {
  description = "SSH user on db-node-1 and db-node-2"
  type        = string
  default     = "root"
}

variable "ssh_key_file" {
  description = "Path to ED25519 private key inside cc-controller"
  type        = string
  default     = "/root/.ssh/id_ed25519"
}
