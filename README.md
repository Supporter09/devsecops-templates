# DevSecOps Templates & Reusable Workflows

[![Self CI](https://github.com/Supporter09/devsecops-templates/actions/workflows/ci-self.yml/badge.svg)](https://github.com/Supporter09/devsecops-templates/actions/workflows/ci-self.yml)
[![Version](https://img.shields.io/github/v/tag/Supporter09/devsecops-templates?label=release&color=2563eb)](https://github.com/Supporter09/devsecops-templates/tags)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-ubuntu--latest-2088FF?logo=githubactions&logoColor=white)](https://github.com/Supporter09/devsecops-templates/actions)

Centralized DevSecOps CI/CD standards, reusable GitHub Actions workflows, and repository baselines for flagship security and engineering repositories (**Malware Analysis**, **Digital Forensics**, **Network Security**, and **Lab IaC**).

## Architecture

![DevSecOps CI/CD Architecture](docs/devsecops-architecture.png)

> Editable diagram source: [docs/devsecops-architecture.drawio](docs/devsecops-architecture.drawio)

- **100% GitHub-hosted (`ubuntu-latest`)** — zero self-hosted runners on public repos.
- **Least-privilege permissions** on every job (`contents: read` by default; `security-events: write` only for SARIF uploads).
- **Auto-detecting checks** — workflows skip language or tool checks automatically when a repo doesn't contain matching files.

## Core Stack

<p>
  <a href="https://github.com/features/actions"><img src="https://img.shields.io/badge/GitHub_Actions-2088FF?style=flat&logo=githubactions&logoColor=white" alt="GitHub Actions" /></a>
  <a href="https://pre-commit.com/"><img src="https://img.shields.io/badge/pre--commit-FAB040?style=flat&logo=precommit&logoColor=black" alt="pre-commit" /></a>
  <a href="https://github.com/gitleaks/gitleaks"><img src="https://img.shields.io/badge/Gitleaks-0F172A?style=flat&logo=git&logoColor=white" alt="Gitleaks" /></a>
  <a href="https://docs.astral.sh/ruff/"><img src="https://img.shields.io/badge/Ruff-D7FF64?style=flat&logo=ruff&logoColor=black" alt="Ruff" /></a>
  <a href="https://trivy.dev/"><img src="https://img.shields.io/badge/Trivy-1904DA?style=flat&logo=trivy&logoColor=white" alt="Trivy" /></a>
  <a href="https://semgrep.dev/"><img src="https://img.shields.io/badge/Semgrep-2ACBA8?style=flat&logo=semgrep&logoColor=black" alt="Semgrep" /></a>
  <a href="https://docs.pytest.org/"><img src="https://img.shields.io/badge/pytest-0A9EDC?style=flat&logo=pytest&logoColor=white" alt="pytest" /></a>
  <a href="https://www.docker.com/"><img src="https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white" alt="Docker" /></a>
  <a href="https://www.sigstore.dev/"><img src="https://img.shields.io/badge/Sigstore_Cosign-4433FF?style=flat&logo=sigstore&logoColor=white" alt="Sigstore Cosign" /></a>
  <a href="https://github.com/dependabot"><img src="https://img.shields.io/badge/Dependabot-025E8C?style=flat&logo=dependabot&logoColor=white" alt="Dependabot" /></a>
</p>

## Reusable Workflows

| Workflow | Checks Included | Target Repos |
| :--- | :--- | :--- |
| [reusable-core.yml](.github/workflows/reusable-core.yml) | Gitleaks, `ruff` + `bandit` + `shellcheck` + `yamllint`, Trivy FS (SARIF), `pytest` | All flagship repos |
| [reusable-dfir.yml](.github/workflows/reusable-dfir.yml) | Blocks raw live binaries (PE/ELF/Mach-O), max file size guard, `.yar`/`.yara` compile check | Malware Analysis & DFIR |
| [reusable-netsec.yml](.github/workflows/reusable-netsec.yml) | Hadolint (Dockerfile), Trivy config (Docker/IaC SARIF), Suricata/Snort `.rules` check | Network Security & Labs |
| [reusable-container.yml](.github/workflows/reusable-container.yml) | Docker build, Trivy image gate, CycloneDX SBOM (`Syft`), keyless OIDC `Cosign` → GHCR | Containerized apps (optional) |

## Repository Templates

All baseline templates live in [templates/](templates/):

- [caller-ci.yml](templates/caller-ci.yml) — Minimal workflow (~15 lines) calling reusable workflows
- [.pre-commit-config.yaml](templates/.pre-commit-config.yaml) — Local shift-left hooks aligned with CI
- [.gitleaks.toml](templates/.gitleaks.toml) — Secret scanning baseline with allowlist for defanged IOCs
- [dependabot.yml](templates/dependabot.yml) — Weekly automated updates for Actions, Python, and Docker
- [SECURITY.md](templates/SECURITY.md) — Vulnerability disclosure & Malware/DFIR safe-handling disclaimer
- [CODEOWNERS](templates/CODEOWNERS) — Default reviewer ownership

## Quick Start

### Bootstrap a flagship repo
```bash
# General repo (Core gates only)
./scripts/bootstrap-repo.sh /path/to/repo --profile core

# Malware Analysis / Digital Forensics repo
./scripts/bootstrap-repo.sh /path/to/malware-repo --profile dfir

# Network Security / Docker Lab repo
./scripts/bootstrap-repo.sh /path/to/netsec-repo --profile netsec
```

### Recommended GitHub Settings
1. Enable **Secret scanning** and **Push protection** (*Settings → Code security*).
2. Enable **Branch protection** on `main` requiring CI status checks before merge.
3. Add the CI badge and **About** description/topics (`devsecops`, `github-actions`, `reusable-workflows`, `security`) to the repo.
