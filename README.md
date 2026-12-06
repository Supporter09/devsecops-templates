# DevSecOps Templates & Reusable Workflows

Centralized DevSecOps CI/CD standards, reusable GitHub Actions workflows, and repository baselines for flagship security & engineering repositories (Malware Analysis, Digital Forensics, Network Security, and Lab IaC).

## Architecture

Editable diagram: [docs/devsecops-architecture.drawio](docs/devsecops-architecture.drawio)

- **100% GitHub-hosted (`ubuntu-latest`)** — zero self-hosted runners on public repos.
- **Least-privilege permissions** on every workflow (`contents: read` by default, `security-events: write` only for SARIF upload).
- **Auto-detecting checks** — workflows skip language/tool checks automatically when a repo doesn't contain those file types.

## Reusable Workflows

| Workflow | Purpose | Target Repos |
| :--- | :--- | :--- |
| `reusable-core.yml` | Gitleaks secret scan, `ruff` + `bandit` + `shellcheck` + `yamllint`, Trivy FS (SARIF), `pytest` | All flagship repos |
| `reusable-dfir.yml` | Blocks raw live executables (PE/ELF/Mach-O), enforces max file size, compile-checks `.yar`/`.yara` rules | Malware Analysis & DFIR |
| `reusable-netsec.yml` | Hadolint (Dockerfile), Trivy config (Docker/IaC SARIF), Suricata/Snort `.rules` syntax check | Network Security & Labs |
| `reusable-container.yml` | Docker build, Trivy image gate, CycloneDX SBOM (`Syft`), keyless OIDC `Cosign`, push to GHCR | Containerized apps (optional) |

## Quick Start

### 1. Publish & tag this template repo
```bash
git init -b main
git add .
git commit -m "feat: initial DevSecOps reusable workflows and templates"
git tag -a v1 -m "v1 baseline"
# Push to GitHub: Supporter09/devsecops-templates (including tags)
git push -u origin main --tags
```

### 2. Bootstrap any flagship repo
```bash
# General repo (Core gates only)
./scripts/bootstrap-repo.sh /path/to/repo --profile core

# Malware Analysis / Digital Forensics repo
./scripts/bootstrap-repo.sh /path/to/malware-repo --profile dfir

# Network Security / Docker Lab repo
./scripts/bootstrap-repo.sh /path/to/netsec-repo --profile netsec
```

### 3. Recommended GitHub Repo Settings
- Enable **Secret scanning** and **Push protection** (Settings → Code security).
- Enable **Branch protection** on `main` requiring CI status checks before merge.
- Add CI status badge to the target repo's `README.md`.
