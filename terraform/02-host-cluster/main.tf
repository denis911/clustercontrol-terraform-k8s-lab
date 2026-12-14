terraform {
  required_version = ">= 1.5.0"

  required_providers {
    clustercontrol = {
      source = "severalnines/clustercontrol"
    }
  }
}

provider "clustercontrol" {
  cc_api_url           = var.cc_api_url
  cc_api_user          = var.cc_api_user
  cc_api_user_password = var.cc_api_user_password
  insecure             = true
}

resource "clustercontrol_db_cluster" "pg17_plane_a" {
  db_cluster_create      = true
  db_cluster_name        = "plane-a-pg17"
  db_cluster_type        = "postgresql"
  db_version             = var.db_version
  db_vendor              = "postgresql"
  db_admin_user_password = var.db_admin_user_password

  db_host {
    hostname = "172.28.0.11"
  }

  db_host {
    hostname = "172.28.0.12"
  }

  ssh_key_file        = var.ssh_key_file
  ssh_user            = var.ssh_user
  db_deploy_agents    = true
  disable_firewall    = true
  disable_selinux     = true
  db_install_software = true
}
