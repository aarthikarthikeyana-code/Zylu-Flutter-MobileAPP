# Zylu Employee Management — Hosting Provider Comparison (`ZYLU_HOSTING_COMPARISON.md`)

*Pricing verified on 2026-12-22 via public provider pricing pages.*

## 1. Application Stack & Resource Profile (From Project Config)
- **Backend**: PHP `^8.2`, Laravel `^11.0`, Laravel Sanctum `^4.0` (`backend/composer.json`)
- **Required PHP Extensions**: `pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json`, `bcmath`, `curl`, `fileinfo`
- **Database**: MySQL 8.0+ (`zylu_employee_management`: `users`, `departments`, `designations`, `employees`, `personal_access_tokens`)
- **Storage & Traffic**: Lightweight REST JSON payloads (< 50 MB DB for thousands of employees; `profile_image` is currently a nullable `VARCHAR(500)` string with no binary upload endpoint).

---

## 2. Hosting Options Comparison

| Criteria | DigitalOcean (Droplet + Managed MySQL) | AWS Lightsail (Compute + Managed MySQL) | Hostinger VPS (KVM 1 / KVM 2) | Laravel Forge + VPS (Add-on) |
|----------|----------------------------------------|-----------------------------------------|-------------------------------|------------------------------|
| **Monthly Cost (USD)** | `$6–$12/mo` Droplet + `$15/mo` Managed MySQL (`$21–$27/mo`) | `$5–$12/mo` Instance + `$15/mo` Managed MySQL (`$20–$27/mo`) | `$4.99–$8.99/mo` intro (24-mo upfront); `$11.99–$14.99/mo` renewal | `+$12/mo` (Hobby) on top of DO/AWS/VPS |
| **Performance** | Dedicated SSD, predictable NVMe/SSD I/O, private VPC DB link | Predictable SSD, Mumbai (`ap-south-1`) low latency for India | 4–8 GB RAM, 50–100 GB NVMe, India data center available | Same as underlying VPS |
| **Database Mgmt** | Fully managed backups, patching, metrics | Fully managed backups, snapshots, optional HA (`$30/mo`) | Self-managed MySQL on same VPS | Automated provisioning & backups |
| **SSL Support** | Free Let's Encrypt via Nginx/Certbot | Free Let's Encrypt or Lightsail Load Balancer | Free Let's Encrypt via Certbot / panel | One-click Let's Encrypt auto-renewal |
| **Backups** | Automated DB backups included; Droplet snapshots extra | Automated DB snapshots included | Weekly VPS backups included; off-server DB dump needed | Automated DB backups (higher tier) |
| **Ease of Maintenance** | High (with Managed DB) | High (with Managed DB) | Medium (manual OS/MySQL patching) | Very High (zero-downtime Git deploys) |

---

## 3. Recommendation
- **Recommended for Production**: **DigitalOcean (BLR1 Bangalore)** or **AWS Lightsail (Mumbai)** with a **2 GB Compute Instance (`$10–$12/mo`) + 1 GB Managed MySQL (`$15/mo`)** (`~$25–$27/mo`). Separating the database onto a managed node gives automated backups, zero-downtime patching, and private VPC isolation.
- **Budget Alternative**: **Hostinger KVM 2** (`~$6.29–$8.99/mo` intro, `$14.99/mo` renewal) if you prefer a single-server setup and are comfortable managing MySQL backups via cron.
