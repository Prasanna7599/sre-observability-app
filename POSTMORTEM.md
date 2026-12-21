# Incident Postmortem: Chaos Test — SRE Flask App Outage

- **Date:** December 2026
- **Severity:** SEV-1 (Simulated Chaos Test)
- **MTTD (Mean Time to Detect):** 45 seconds (Prometheus `AppDown` fired after 30s buffer)
- **MTTR (Mean Time to Recover):** 60 seconds (`docker start sre-app`)

## 1. Executive Summary
During a planned Chaos Engineering game day, the `sre-app` container was stopped to validate symptom-based alerting and incident detection speed.

## 2. Root Cause
Controlled fault injection (`docker stop sre-app`) terminated the Flask process on port 5000.

## 3. What Went Well
- Prometheus detected `up{job="sre-app"} == 0` within 15 seconds.
- `AppDown` alert transitioned cleanly from Pending to Firing at 45 seconds.
- Service recovered immediately upon container restart with zero data loss.

## 4. Action Items (System Improvements)
- [ ] Add Kubernetes Liveness/Readiness probes & multi-replica Deployment (Phase 3) for automatic self-healing.
- [ ] Connect Alertmanager to Slack/Discord webhook for mobile on-call notifications.
