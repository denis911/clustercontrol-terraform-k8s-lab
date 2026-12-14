terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "docker" {}

resource "tls_private_key" "ssh_key" {
  algorithm = "ED25519"
}

resource "docker_network" "cc_lab_net" {
  name   = var.network_name
  driver = "bridge"

  ipam_config {
    subnet  = var.subnet
    gateway = var.gateway
  }
}

locals {
  nodes = {
    "cc-controller" = {
      ip     = "172.28.0.10"
      memory = 4096
      ports = [
        { internal = 443, external = 9443 },
        { internal = 9501, external = 9501 },
        { internal = 50051, external = 50051 },
      ]
    }
    "db-node-1" = {
      ip     = "172.28.0.11"
      memory = 2048
      ports  = []
    }
    "db-node-2" = {
      ip     = "172.28.0.12"
      memory = 2048
      ports  = []
    }
  }
}

resource "docker_container" "nodes" {
  for_each = local.nodes

  name       = each.key
  hostname   = each.key
  image      = var.image_name
  privileged = true
  memory     = each.value.memory

  mounts {
    target    = "/sys/fs/cgroup"
    source    = "/sys/fs/cgroup"
    type      = "bind"
    read_only = false
  }

  tmpfs = {
    "/run"      = ""
    "/run/lock" = ""
    "/tmp"      = ""
  }

  networks_advanced {
    name         = docker_network.cc_lab_net.name
    ipv4_address = each.value.ip
  }

  upload {
    content     = tls_private_key.ssh_key.public_key_openssh
    file        = "/root/.ssh/authorized_keys"
    permissions = "0600"
  }

  dynamic "upload" {
    for_each = each.key == "cc-controller" ? [1] : []
    content {
      content     = tls_private_key.ssh_key.private_key_openssh
      file        = "/root/.ssh/id_ed25519"
      permissions = "0600"
    }
  }

  dynamic "ports" {
    for_each = each.value.ports
    content {
      internal = ports.value.internal
      external = ports.value.external
    }
  }
}
