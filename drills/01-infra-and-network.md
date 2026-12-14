# Drill 01: Infrastructure & Network Bring-Up

**Goal:** Build the Ubuntu 22.04 `systemd` base image, provision `cc_lab_net` (`172.28.0.0/24`) and the 3 system containers via Terraform, and verify passwordless SSH from `cc-controller` to `db-node-1` and `db-node-2`.

## 1. Build the Base Image

```bash
docker build -f docker/Dockerfile.systemd-node -t cc-systemd-node:latest docker/
```

## 2. Provision Infrastructure with Terraform

```bash
terraform -chdir=terraform/01-infra init
terraform -chdir=terraform/01-infra validate
terraform -chdir=terraform/01-infra plan
terraform -chdir=terraform/01-infra apply -auto-approve
```

## 3. Verify Network & Containers

```bash
docker network inspect cc_lab_net --format '{{range .IPAM.Config}}{{.Subnet}} (gw {{.Gateway}}){{end}}'
docker ps --filter "network=cc_lab_net" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

## 4. Verify `systemd` and Passwordless SSH

```bash
docker exec cc-controller systemctl is-system-running --wait
docker exec cc-controller ssh -o StrictHostKeyChecking=no root@172.28.0.11 hostname
docker exec cc-controller ssh -o StrictHostKeyChecking=no root@172.28.0.12 hostname
```

**Success Criteria:** Both `db-node-1` and `db-node-2` return their hostnames without prompting for a password.

## 5. Teardown (When Finished With the Lab)

```bash
terraform -chdir=terraform/01-infra destroy -auto-approve
```

Verify no lab state or containers remain:

```bash
terraform -chdir=terraform/01-infra state list
docker ps -a
docker network ls
```

Next: [Drill 02: Install ClusterControl 2.5.x](02-install-clustercontrol.md)
