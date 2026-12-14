variable "image_name" {
  description = "Docker image for systemd-enabled Ubuntu 22.04 nodes"
  type        = string
  default     = "cc-systemd-node:latest"
}

variable "network_name" {
  description = "Docker bridge network name"
  type        = string
  default     = "cc_lab_net"
}

variable "subnet" {
  description = "CIDR subnet for the lab bridge network"
  type        = string
  default     = "172.28.0.0/24"
}

variable "gateway" {
  description = "Gateway IP for the lab bridge network"
  type        = string
  default     = "172.28.0.1"
}
