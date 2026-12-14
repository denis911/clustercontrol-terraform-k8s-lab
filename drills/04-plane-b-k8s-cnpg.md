# Drill 04: Plane B — Kubernetes & CloudNativePG (CNPG)

> [!IMPORTANT]
> **30-Day Enterprise Trial Notice:** Plane B Kubernetes Operator Management (`kuber-proxy` + `kuber-agent`) is available during ClusterControl's automatic 30-day Enterprise trial and gates under Community Edition after Day 30.

**Goal:** Connect Docker Desktop Kubernetes to ClusterControl via `kuber-agent`, deploy CloudNativePG, and test self-healing failover.

## 1. Enable Kubernetes & Connect Environment

Follow [kubernetes/README-k8s-setup.md](../kubernetes/README-k8s-setup.md) to:
1. Enable Kubernetes in Docker Desktop and verify `kubectl get nodes`.
2. Connect the environment in ClusterControl UI (`host.docker.internal:50051`) and install `kuber-agent` in `severalnines-system`.
3. Deploy the CloudNativePG operator in `cnpg-system` and `pg-plane-b` (2 instances) in `db-prod`.

## 2. Test Self-Healing Failover

```bash
kubectl -n db-prod get pods -L role
# Delete the primary pod and watch CNPG promote the replica
kubectl -n db-prod delete pod pg-plane-b-1
kubectl -n db-prod get pods -w
```

Confirm the updated primary/replica topology in the ClusterControl **Kubernetes** view.
