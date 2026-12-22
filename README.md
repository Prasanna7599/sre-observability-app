# SRE Observability & Automated Cloud Deployment Platform

![AWS](https://img.shields.io/badge/AWS-EC2%20ap--south--1-FF9900?style=flat&logo=amazonaws)
![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=flat&logo=terraform)
![Docker](https://img.shields.io/badge/Container-Docker%20Compose-2496ED?style=flat&logo=docker)
![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?style=flat&logo=githubactions)
![Prometheus](https://img.shields.io/badge/Monitoring-Prometheus-E6522C?style=flat&logo=prometheus)
![Grafana](https://img.shields.io/badge/Dashboards-Grafana-F46800?style=flat&logo=grafana)

## 1. Project Overview
An end-to-end **Site Reliability Engineering (SRE) & DevOps** project demonstrating automated cloud provisioning, zero-touch CI/CD, full-stack observability, symptom-based alerting, and controlled Chaos Engineering on AWS.

## 2. Architecture
```text
[Developer WSL2] --git push--> [GitHub Repo] --> [GitHub Actions CI/CD]
                                                    |-- 1. pytest Unit Tests
                                                    |-- 2. Docker Build & Push (:latest, :sha)
                                                    |-- 3. SSH Deploy to AWS EC2
                                                               |
[Terraform IaC] --provisions--> [AWS EC2 t3.micro (ap-south-1) + Security Group]
                                       |
                        [Docker Compose Bridge Network]
                         |-- Flask App (:5000 /health, /metrics)
                         |-- Node Exporter (:9100 Host CPU/RAM/Disk)
                         |-- Prometheus (:9090 TSDB + alert_rules.yml)
                         |-- Grafana (:3000 Live Dashboards & Alerts)
```

## 3. Tech Stack
| Layer | Tool / Technology | Purpose |
| :--- | :--- | :--- |
| **Application** | Python 3.11, Flask, `pytest` | Microservice exposing `/health` and Prometheus `/metrics` |
| **Containerization** | Docker, Docker Compose | Multi-container orchestration with internal DNS & persistent volumes |
| **Infrastructure as Code** | Terraform (HCL) | Automated AWS EC2 (`t3.micro`) & Security Group provisioning |
| **CI/CD** | GitHub Actions, Docker Hub | Automated testing, immutable `:sha` image tagging, SSH deployment |
| **Observability** | Prometheus, Node Exporter, Grafana | Four Golden Signals monitoring, PromQL queries, visual dashboards |
| **SRE Practices** | Alert Rules, `stress-ng`, Postmortem | Chaos testing (`AppDown`, `HighCPUUsage`) & blameless incident review |

## 4. SLIs, SLOs & Error Budget
| Metric | SLI (Measurement) | SLO (Target) | Monthly Error Budget |
| :--- | :--- | :--- | :--- |
| **Availability** | `% of successful /health scrapes (up == 1)` | `99.9%` | `43.2 minutes / 30 days` |
| **CPU Saturation** | `100 - avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100` | `< 80% sustained` | Alert fires after `1m` |

## 5. Chaos Testing & Blameless Postmortem
- **App Crash Simulation:** Executed `docker stop sre-app` → Prometheus detected outage in 15s and fired `AppDown` at 45s (MTTD: 45s, MTTR: 60s).
- **CPU Saturation Test:** Executed `stress-ng --cpu 2 --timeout 90s` → Verified Grafana CPU spike to ~100% and `HighCPUUsage` alert firing.
- Read the full incident report in **[POSTMORTEM.md](./POSTMORTEM.md)**.

## 6. Visual Proof
| Grafana Node Exporter Dashboard | Prometheus Targets (All UP) |
| :---: | :---: |
| ![Grafana Dashboard](docs/images/grafana-dashboard.png) | ![Prometheus Targets](docs/images/prometheus-targets.png) |

| Prometheus Alert Firing (Chaos Test) | GitHub Actions Green Pipeline |
| :---: | :---: |
| ![Alert Firing](docs/images/prometheus-alert-firing.png) | ![GitHub Actions](docs/images/github-actions-green.png) |

## 7. How to Run Locally / Provision on AWS
```bash
# 1. Provision AWS EC2 via Terraform
cd terraform && terraform init && terraform apply

# 2. Launch Full Observability Stack on EC2
cd monitoring && docker compose up -d
```
