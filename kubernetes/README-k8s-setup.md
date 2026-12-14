# Plane B: Docker Desktop Kubernetes & CloudNativePG (CNPG) Setup

> [!IMPORTANT]
> **30-Day Enterprise Trial Notice:** Plane B Kubernetes Operator Management (`kuber-proxy` + `kuber-agent`) is unlocked during ClusterControl's automatic **30-day Enterprise Edition trial**. After Day 30, ClusterControl reverts to the perpetual free **Community Edition (CE)** and Kubernetes orchestration is gated unless licensed.

---

## 1. Enable Docker Desktop Kubernetes

1. Open **Docker Desktop** -> **Settings** -> **Kubernetes** -> check **Enable Kubernetes** -> **Apply & Restart**.
2. Verify the local cluster is ready:

```bash
kubectl config use-context docker-desktop
kubectl get nodes
```

---

## 2. Connect Kubernetes to ClusterControl (`kuber-agent` -> `kuber-proxy`)

1. Open the ClusterControl Web UI at `https://localhost:9443`.
2. Navigate to **Kubernetes** -> **Environments** -> **Connect Environment**.
3. Set the gRPC target host to `host.docker.internal:50051` so pods inside Docker Desktop Kubernetes can reach `kuber-proxy` running inside `cc-controller`.
4. Copy the generated `helm install` command from the UI and run it to deploy `kuber-agent` into the `severalnines-system` namespace:

```bash
kubectl create namespace severalnines-system --dry-run=client -o yaml | kubectl apply -f -
# Run the exact helm upgrade --install command provided by the ClusterControl UI
kubectl -n severalnines-system get pods
```

---

## 3. Deploy CloudNativePG (CNPG) Operator & 2-Node PostgreSQL Cluster

Install the CloudNativePG operator into `cnpg-system`:

```bash
helm repo add cnpg https://cloudnative-pg.github.io/charts
helm repo update
helm upgrade --install cnpg cnpg/cloudnative-pg \
  --namespace cnpg-system \
  --create-namespace \
  --wait
```

Create a 2-instance PostgreSQL cluster in the `db-prod` namespace:

```bash
kubectl create namespace db-prod --dry-run=client -o yaml | kubectl apply -f -

cat <<'EOF' | kubectl apply -n db-prod -f -
apiVersion: postgresql.cnpg.io/v1
kind: Cluster
metadata:
  name: pg-plane-b
spec:
  instances: 2
  storage:
    size: 2Gi
EOF

kubectl -n db-prod get cluster,pods,pvc
```

---

## 4. Lab Drills

### Drill 1: Observe Self-Healing & Failover
1. Identify the primary pod: `kubectl -n db-prod get pods -L role`.
2. Delete the primary pod (`kubectl -n db-prod delete pod <primary-pod>`) and watch CNPG promote the replica and recreate the pod (`kubectl -n db-prod get pods -w`).
3. Confirm the topology update appears in the ClusterControl **Kubernetes** view.

### Drill 2: Scale Replicas
1. Scale `pg-plane-b` from 2 to 3 instances:
   `kubectl -n db-prod patch cluster pg-plane-b --type merge -p '{"spec":{"instances":3}}'`
2. Verify the third pod and PVC are provisioned, then scale back to `2` to stay within the ~14 GB RAM budget.

### Drill 3: Backup & Restore
1. Configure an ObjectStore / Barman backup target (or volume snapshot) for `pg-plane-b` via ClusterControl UI or a CNPG `Backup` CRD:
   ```yaml
   apiVersion: postgresql.cnpg.io/v1
   kind: Backup
   metadata:
     name: pg-plane-b-backup-1
   spec:
     cluster:
       name: pg-plane-b
   ```
2. Verify backup completion with `kubectl -n db-prod get backup`.
