# Hybrid ClusterControl Fleet Lab (Containers + Kubernetes + IaC)

> [!IMPORTANT]
> ## Licensing, Trial Behavior & Legal Disclaimer
> - **Independent Educational Lab:** This repository is a community-created, educational lab. It is **not** affiliated with, endorsed by, or supported by Severalnines AB.
> - **Trademarks:** "Severalnines", "ClusterControl", and "CCX" are registered trademarks of Severalnines AB.
> - **No Vendored Proprietary Software:** This repository contains **zero** Severalnines `.deb`/`.rpm` packages, installer blobs, or pre-built ClusterControl container images. The `scripts/install-cc.sh` script dynamically fetches `install-cc` from Severalnines' official URL (`https://severalnines.com/downloads/cmon/install-cc`) at runtime so every user directly accepts Severalnines' End User License Agreement (EULA).
> - **30-Day Enterprise Trial vs. Community Edition (CE):** Fresh online installations automatically activate a **30-day Enterprise Edition trial** (no credit card required), unlocking Plane B (Kubernetes Operator Management via `kuber-proxy` + `kuber-agent`), automated backups, load balancers, and auto-failover. After 30 days, ClusterControl automatically reverts to the perpetual free **Community Edition (CE)**, where Plane A basic host-based deployment and monitoring remain active while commercial Day-2 features and Kubernetes orchestration are gated.
> - **No Anti-Circumvention:** This repository intentionally contains no scripts, cron jobs, or instructions to bypass, reset, or extend the 30-day evaluation period. Commercial or production use of Advanced/Enterprise features requires a license from Severalnines AB.

---

## What You Will Learn

Enterprise database estates rarely live in a single runtime paradigm. Most organizations run a hybrid mix of stateful databases on traditional Linux servers/VMs alongside newer cloud-native workloads on Kubernetes operators.

This local, zero-cloud-cost lab (designed for a Windows 11 workstation with 32 GB RAM and Docker Desktop) teaches you how to operate **both planes side-by-side** under **Severalnines ClusterControl 2.5.x**:

1. **Plane A — Traditional Host Operations:** Provisioning and managing a 2-node **PostgreSQL 17** replication cluster on `systemd`-enabled Ubuntu 22.04 containers using **Terraform** (`kreuzwerker/docker` + `severalnines/clustercontrol`) and agentless SSH + CMON.
2. **Plane B — Cloud-Native Kubernetes Operations:** Connecting **Docker Desktop Kubernetes** to ClusterControl via an outbound gRPC tunnel (`kuber-agent` Helm chart → `kuber-proxy:50051`) and managing **CloudNativePG (CNPG)** PostgreSQL clusters.
3. **Control-Plane Boundaries:** Understanding why `cmon` tracks Plane A hosts while `kuber-proxy` bridges Plane B Kubernetes CRDs—and why you use Terraform for Plane A vs. UI/GitOps for Plane B.

---

## Architecture & Network Topology

All containers run on an isolated Docker bridge network (`cc_lab_net`, `172.28.0.0/24`):

```text
+--------------------------------------------------------------------------+
| WINDOWS 11 HOST (32 GB RAM, Docker Desktop + WSL2)                       |
|                                                                          |
|  [ Engineer Browser ]              [ Terraform CLI ]                     |
|    https://localhost:9443            Docker Provider + CC Provider       |
|           |                                 |                            |
|           v                                 v                            |
|  +--------------------------------------------------------------------+  |
|  | DOCKER BRIDGE NETWORK: cc_lab_net (172.28.0.0/24, GW 172.28.0.1)  |  |
|  |                                                                    |  |
|  |  +--------------------------------------------------------------+  |  |
|  |  | cc-controller (172.28.0.10)                                  |  |  |
|  |  | - OS: Ubuntu 22.04 System Container (+ systemd + sshd)       |  |  |
|  |  | - Software: ClusterControl 2.5.x (Ops-C UI, CMON, kuber-proxy) |  |  |
|  |  | - Ports: 9443->443 (Web UI), 9501->9501 (RPC), 50051 (gRPC)  |  |  |
|  |  +-------+------------------------+------------------------+----+  |  |
|  |          |                        |                        |        |  |
|  |          | PLANE A: Agentless SSH |                        |        |  |
|  |          | (CMON + Terraform)     |                        |        |  |
|  |          v                        v                        |        |  |
|  |  +---------------+        +---------------+                |        |  |
|  |  | db-node-1     |        | db-node-2     |                |        |  |
|  |  | 172.28.0.11   |        | 172.28.0.12   |                |        |  |
|  |  | Ubuntu 22.04  |        | Ubuntu 22.04  |                |        |  |
|  |  | + systemd     |        | + systemd     |                |        |  |
|  |  | + sshd + sudo |        | + sshd + sudo |                |        |  |
|  |  | Role: Primary |        | Role: Replica |                |        |  |
|  |  +---------------+        +---------------+                |        |  |
|  +------------------------------------------------------------+--------+  |
|                                                               |           |
|  +------------------------------------------------------------+--------+  |
|  | PLANE B: DOCKER DESKTOP KUBERNETES                                  |  |
|  |                                                            |        |  |
|  |  +------------------------------------+                    |        |  |
|  |  | Namespace: severalnines-system     |                    |        |  |
|  |  | - kuber-agent (Helm Chart)         |--- gRPC (50051) ---+        |  |
|  |  |   (Outbound connection to proxy)   |    (host.docker.internal)   |  |
|  |  +-----------------+------------------+                             |  |
|  |                    | Reconciles CRDs                                |  |
|  |                    v                                                |  |
|  |  +------------------------------------+                             |  |
|  |  | Namespace: cnpg-system / db-prod   |                             |  |
|  |  | - CloudNativePG Operator (CNPG)    |                             |  |
|  |  | - PostgreSQL Pods + PVCs           |                             |  |
|  |  +------------------------------------+                             |  |
|  +---------------------------------------------------------------------+  |
+--------------------------------------------------------------------------+
```

---

## Why These Technologies? (And Alternatives)

| Layer | Chosen Tool | Why We Chose It | Common Alternatives |
| :--- | :--- | :--- | :--- |
| **Infrastructure & Plane A IaC** | **Terraform** (`kreuzwerker/docker`, `severalnines/clustercontrol`) | Declarative state, idempotent provisioning, and native ClusterControl provider support for host-based clusters. | Ansible (imperative/push), Pulumi (general-purpose languages), OpenTofu, raw Bash scripts. |
| **Plane A Nodes** | **Ubuntu 22.04 `systemd` Containers** | Full `init`/`systemd`, `sshd`, and `apt` semantics with ~2x–3x lower RAM overhead and sub-10s boot compared to VMs. | Hyper-V / VirtualBox / Vagrant VMs, cloud EC2/GCE instances. |
| **Plane B Orchestration** | **Docker Desktop Kubernetes + CloudNativePG (CNPG)** | Zero-setup local K8s on Windows 11; CNPG is a CNCF-grade PostgreSQL operator with declarative CRDs, self-healing, and PVC management. | Kind / Minikube / k3d, Zalando Postgres Operator, Patroni on VMs. |
| **Control Plane** | **ClusterControl 2.5.x** (via `install-cc`) | Freshly installs `Ops-C` UI, `cmon`, and `kuber-proxy`. (The older `severalnines/clustercontrol` Docker Hub image is deprecated at v2.0.0 and lacks K8s support.) | Separate disconnected tools (pgAdmin + Prometheus + kubectl). |

---

## Key Architecture Decisions & Tradeoffs

1. **IaC Split Across Planes:**
   - *Decision:* Use Terraform for Plane A (`01-infra` and `02-host-cluster`), and ClusterControl UI / GitOps for Plane B.
   - *Tradeoff:* Two declarative mechanisms instead of one, because Kubernetes operator clusters are bridged via `kuber-proxy` rather than stored in `cmon`.
2. **Feature Continuity After Day 30:**
   - *Decision:* Rely on the standard 30-day Enterprise trial followed by perpetual Community Edition (CE).
   - *Tradeoff:* Plane B Kubernetes orchestration and automated backups/failover lock after Day 30 unless licensed, while Plane A host deployment and monitoring remain permanently functional.
3. **Privileged System Containers (`--privileged` + cgroup mount):**
   - *Decision:* Required so `systemd` (`/sbin/init`) boots inside Docker/WSL2.
   - *Tradeoff:* Strictly for isolated local labs—never use this container model in multi-tenant production.
4. **Shared WSL2 Kernel & Virtual Volumes:**
   - *Decision:* Lightweight local Docker volumes on WSL2.
   - *Tradeoff:* Per-node `sysctl` kernel tuning and realistic block-device I/O latency cannot be benchmarked accurately.
5. **Installer Path (`/root/install-cc` vs. `/tmp/install-cc`):**
   - *Decision:* `scripts/install-cc.sh` downloads `install-cc` to `/root/install-cc` instead of `/tmp/install-cc`.
   - *Why:* Severalnines' official docs use `/tmp` for standard Linux VMs, but `systemd` containers mount `/tmp` as `tmpfs` with `noexec` (and `docker cp` writes under the `tmpfs` mount). `/root` (`0700`) is safe from unprivileged `/tmp` race conditions; the only tradeoff is that `/root/install-cc` persists until manually removed.

---

## Resource Budget (~14 GB RAM)

Designed to run comfortably on a **32 GB RAM** workstation:

| Component | RAM Limit | CPU |
| :--- | :--- | :--- |
| `cc-controller` | 4 GB | 2 vCPU |
| `db-node-1` + `db-node-2` | 2 GB each (4 GB total) | 1 vCPU each |
| Docker Desktop Kubernetes (CNPG + 2 PG pods) | ~6 GB | Shared |
| **Total Lab Footprint** | **~14 GB** | Leaves ~18 GB free |

---

## Prerequisites (Windows 11)

- **Docker Desktop** (with WSL2 backend and **Kubernetes** enabled in *Settings → Kubernetes* for Plane B)
- **Terraform CLI** (not bundled with Docker Desktop). Install using either:
  - **winget:**
    ```powershell
    winget install Hashicorp.Terraform
    ```
  - **Chocolatey** (run in an Administrator terminal):
    ```powershell
    choco install terraform -y
    ```
  Open a new terminal and verify with `terraform -version`.

---

## Repository Structure

```text
clustercontrol-terraform-k8s-lab/
├── agent_docs/                  # SDD specs (project_spec.txt, architecture.txt)
├── docker/
│   └── Dockerfile.systemd-node  # Ubuntu 22.04 + systemd + sshd + sudo
├── terraform/
│   ├── 01-infra/                # Network, image, 3 system containers, SSH keys
│   └── 02-host-cluster/         # Plane A: Terraform CC provider (PostgreSQL 17)
├── kubernetes/
│   └── README-k8s-setup.md      # Plane B: Docker Desktop K8s + kuber-agent + CNPG
├── drills/                      # Step-by-step student lab drills (01..04)
├── scripts/
│   └── install-cc.sh            # Dynamically fetches & runs official install-cc
├── review/                      # Code review reports
└── README.md                    # You are here
```

---

## Lab Drills

1. [Drill 01: Infrastructure & Network Bring-Up](drills/01-infra-and-network.md)
2. [Drill 02: Install ClusterControl 2.5.x](drills/02-install-clustercontrol.md)
3. [Drill 03: Plane A — PostgreSQL 17 via Terraform](drills/03-plane-a-terraform-pg17.md)
4. [Drill 04: Plane B — Kubernetes & CloudNativePG](drills/04-plane-b-k8s-cnpg.md)
