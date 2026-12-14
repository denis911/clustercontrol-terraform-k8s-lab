output "network_name" {
  description = "Docker bridge network name"
  value       = docker_network.cc_lab_net.name
}

output "controller_ip" {
  description = "IP address of cc-controller"
  value       = local.nodes["cc-controller"].ip
}

output "db_node_ips" {
  description = "IP addresses of database nodes"
  value = [
    local.nodes["db-node-1"].ip,
    local.nodes["db-node-2"].ip,
  ]
}

output "ssh_public_key" {
  description = "Generated ED25519 SSH public key"
  value       = tls_private_key.ssh_key.public_key_openssh
}
