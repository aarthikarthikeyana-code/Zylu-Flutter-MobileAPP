# Zylu Employee Management — Production Server Architecture (`ZYLU_PRODUCTION_ARCHITECTURE.md`)

## 1. Architecture Diagram
```text
┌─────────────────────────────────────────────┐
│   Android App (Zylu Employee Management)    │
│   com.zylu.employee_management (HTTPS only) │
└──────────────────────┬──────────────────────┘
                       │ TLS 1.2/1.3 (HTTPS)
                       │ https://api.<your-domain>/api
                       ▼
┌─────────────────────────────────────────────┐
│      Cloud DNS + UFW Firewall (80/443)      │
└──────────────────────┬──────────────────────┘
                       ▼
┌─────────────────────────────────────────────┐
│   Ubuntu 24.04 LTS App Server (Nginx +      │
│   PHP 8.2-FPM + Laravel 11 + Supervisor)    │
│   • Sanctum Auth + Rate Limiting (throttle) │
│   • Daily Logs (storage/logs/laravel.log)   │
└──────────────────────┬──────────────────────┘
                       │ Private VPC Network (SSL)
                       ▼
┌─────────────────────────────────────────────┐
│   Managed MySQL 8.0 Database                │
│   Database: zylu_employee_management        │
│   • Automated Daily Snapshots               │
└─────────────────────────────────────────────┘
```

---

## 2. Domain, DNS & Environment Strategy
- **Production API Domain**: `https://api.<your-domain>` (DNS `A` record pointing to the Nginx server's static IPv4).
- **Staging API Domain**: `https://staging-api.<your-domain>` (optional separate `.env` and database).
- **SSL Certificate**: Let's Encrypt via Certbot (`certbot --nginx`) with automatic 90-day renewal and HTTP → HTTPS `301` redirect.
- **Flutter Production Build**:
  ```powershell
  flutter build apk --release --dart-define=API_BASE_URL=https://api.<your-domain>/api
  ```
  *(In `lib/core/config/api_config.dart`, `kReleaseMode` enforces HTTPS and disables offline demo credential fallback.)*

---

## 3. Security, Logging & Monitoring
- **Firewall (UFW)**: Allow only `22/tcp` (SSH key-only, restricted IP if possible), `80/tcp`, and `443/tcp`.
- **Database Access**: MySQL bound to private VPC IP only (`DB_HOST`), never exposed to the public internet.
- **Environment Secrets**: `backend/.env` (`APP_ENV=production`, `APP_DEBUG=false`, `CORS_ALLOWED_ORIGINS=https://<domain>`) with `600` file permissions.
- **Monitoring & Logging**: Laravel daily log rotation (`LOG_CHANNEL=daily`), UptimeRobot/CloudWatch HTTP health check on `/up` every 5 minutes, and disk/CPU alerts.
