# Drill 03: Plane A — PostgreSQL 17 via Terraform

**Goal:** Deploy a 2-node PostgreSQL 17 streaming replication cluster across `db-node-1` (`172.28.0.11`) and `db-node-2` (`172.28.0.12`) using the `severalnines/clustercontrol` Terraform provider.

## 1. Initialize & Apply Plane A Cluster

Set your ClusterControl API password and PostgreSQL admin password, then apply:

**Windows CMD:**
```cmd
set TF_VAR_cc_api_user_password=ChangeMe_Cmon123!
set TF_VAR_db_admin_user_password=ChangeMe_Pg123!
```

**Bash / WSL:**
```bash
export TF_VAR_cc_api_user_password="ChangeMe_Cmon123!"
export TF_VAR_db_admin_user_password="ChangeMe_Pg123!"
```

```bash
terraform -chdir=terraform/02-host-cluster init
terraform -chdir=terraform/02-host-cluster apply -auto-approve
```

## 2. Verify in `s9s` CLI & Web UI

```bash
docker exec cc-controller s9s cluster --list --long
docker exec cc-controller s9s node --list --long
```

Open `https://localhost:9443` and confirm `plane-a-pg17` shows both `172.28.0.11` (Primary) and `172.28.0.12` (Replica) as healthy.

Next: [Drill 04: Plane B — Kubernetes & CloudNativePG](04-plane-b-k8s-cnpg.md)
