# Zylu Employee Management — Hosting Cost Estimate (`ZYLU_HOSTING_COST_ESTIMATE.md`)

*Pricing verified on 2026-12-22. Currency in USD (INR equivalents vary with exchange rate and 18% GST where applicable).*

---

## Option A: Recommended Production Architecture (DigitalOcean or AWS Lightsail)

| Component | Specification | Estimated Monthly Cost | Notes |
|-----------|--------------|------------------------|-------|
| **Compute Server** | 2 GB RAM / 1 vCPU SSD (DO Basic or AWS Lightsail) | `$10.00 – $12.00 / mo` | Runs Nginx + PHP 8.2-FPM + Laravel 11 |
| **Managed MySQL** | 1 GB RAM / 1 vCPU Standard Node | `$15.00 / mo` | Automated backups & patching included |
| **SSL Certificate** | Let's Encrypt (Certbot) | `$0.00 / mo` | Free, auto-renewed |
| **Domain Name** | `.com` / `.in` domain (amortized) | `~$1.00 – $1.50 / mo` | Billed annually (`~$12–$18/yr`) |
| **Backups / Snapshots** | Managed DB backups included; optional server snapshots | `$0.00 – $2.40 / mo` | Server snapshots ~20% of Droplet cost |
| **Monitoring** | UptimeRobot Free Tier (`/up` endpoint) | `$0.00 / mo` | 5-minute HTTP checks |
| **Total Monthly Estimate** | | **`~$26.00 – $30.90 / mo`** | *(+ Optional Laravel Forge `$12/mo`)* |

---

## Option B: Budget Single-VPS Architecture (Hostinger KVM)

| Component | Specification | Estimated Monthly Cost | Notes |
|-----------|--------------|------------------------|-------|
| **VPS (App + MySQL)** | Hostinger KVM 2 (2 vCPU, 8 GB RAM, 100 GB NVMe) | `$6.29 – $8.99 / mo` *(intro)* / `$14.99 / mo` *(renewal)* | Requires 24-month upfront billing for intro rate |
| **SSL Certificate** | Let's Encrypt | `$0.00 / mo` | Free |
| **Domain Name** | `.com` / `.in` (amortized) | `~$1.00 – $1.50 / mo` | Annual billing |
| **Backups** | Weekly VPS backups included | `$0.00 / mo` | Recommend adding off-server `mysqldump` |
| **Total Monthly Estimate** | | **`~$7.29 – $10.49 / mo` (intro)** / **`~$16.49 / mo` (renewal)** | Self-managed OS & MySQL |
