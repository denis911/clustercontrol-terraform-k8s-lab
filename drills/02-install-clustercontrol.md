# Drill 02: Install ClusterControl 2.5.x

**Goal:** Dynamically fetch and run Severalnines' official `install-cc` script inside `cc-controller` and verify `cmon` and `kuber-proxy` are active.

## 1. Copy & Run `scripts/install-cc.sh`

```bash
docker cp scripts/install-cc.sh cc-controller:/root/install-cc.sh
docker exec -e S9S_CMON_PASSWORD='ChangeMe_Cmon123!' -e S9S_ROOT_PASSWORD='ChangeMe_Root123!' \
  cc-controller bash -c "chmod +x /root/install-cc.sh && /root/install-cc.sh"
```

## 2. Verify Services

```bash
docker exec cc-controller systemctl status cmon kuber-proxy --no-pager
```

## 3. Access the Web UI

Open `https://localhost:9443` in your browser and log in to confirm the Ops-C UI is reachable.

Next: [Drill 03: Plane A — PostgreSQL 17 via Terraform](03-plane-a-terraform-pg17.md)
