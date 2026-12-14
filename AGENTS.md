# AGENTS.md

## Commands

- `terraform -chdir=terraform/01-infra fmt -check -recursive` — check Terraform formatting
- `terraform -chdir=terraform/01-infra validate` — validate infra Terraform config
- `terraform -chdir=terraform/02-host-cluster validate` — validate Plane A cluster Terraform config
- `docker build -f docker/Dockerfile.systemd-node -t cc-systemd-node:latest docker/` — build systemd node image
- `bash -n scripts/install-cc.sh` — check shell script syntax

## Rules

- **SDD & Issue-Driven Workflow:** Tasks are groomed GitHub issues executed one at a time following [`_docs/process.md`](_docs/process.md) and [`_docs/team/pm.md`](_docs/team/pm.md). Read acceptance criteria before starting and before closing.
- **Spec Authority:** All architecture, networking (`172.28.0.0/24`), and licensing rules are defined in [`agent_docs/project_spec.txt`](agent_docs/project_spec.txt) and [`agent_docs/architecture.txt`](agent_docs/architecture.txt).
- **Licensing & IP Compliance (Non-Negotiable):**
  - Never vendor Severalnines `.deb`/`.rpm` archives, installer blobs, or pre-built ClusterControl images.
  - Always fetch `install-cc` dynamically from `https://severalnines.com/downloads/cmon/install-cc`.
  - Never pull the deprecated `severalnines/clustercontrol` Docker Hub image.
  - Never include scripts or instructions to bypass, reset, or extend the 30-day Enterprise trial.
- **Context7 MCP Verification Rule:** Coding agents MUST verify Terraform provider syntax (`kreuzwerker/docker`, `severalnines/clustercontrol`), Helm/CNPG CRD syntax, and Docker/systemd patterns using Context7 MCP (`resolve-library-id`, `query-docs`) before implementing changes.
- **Ponytail Lean-Coding Guardrail (`.agents/rules/ponytail.md`):**
  - Minimal Viable Diffs (MVD) — avoid speculative abstractions or boilerplate.
  - Keep scripts, Terraform configs, and docs concise, modular, and reproducible.

## 3-Agent Workflow

1. **Architect / PM (Bootstrap Agent):**
   - Oversees architecture, maintains `agent_docs/`, and grooms GitHub issues using [`_docs/task-template.md`](_docs/task-template.md).
2. **Coding Agent:**
   - Implements one groomed GitHub issue at a time under Ponytail guardrails.
   - Runs verification checks (`terraform fmt -check`, `terraform validate`, `docker build`, `bash -n`, and smoke tests where applicable).
   - Commits changes to `main`, pushes to GitHub, and closes the issue.
3. **Code Review Agent (Claude):**
   - Reviews changes in a separate context, ignoring non-source noise (`.terraform/`, `*.tfstate*`, `to_delete/`).
   - Saves structured reports to `review/YYYY-MM-DD-code-review-Claude.md` with YAML frontmatter (`risk_score: 1-5`, `breaking_changes: true|false`, `effort_estimate: low|medium|high`).
   - Critical findings (`risk_score >= 3`) are groomed into new GitHub issues before proceeding.
