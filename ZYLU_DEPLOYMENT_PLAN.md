# Zylu Employee Management — Server & Database Deployment Plan (`ZYLU_DEPLOYMENT_PLAN.md`)

> **Status**: Planning document only. No server has been provisioned and no deployment has been executed.

---

## Phase 1: Infrastructure & Domain Provisioning
1. Register/configure domain and point `api.<your-domain>` (`A` record) to the compute server's static IPv4.
2. Provision Ubuntu 24.04 LTS server (`2 GB RAM`) in Bangalore/Mumbai region + Managed MySQL 8.0 (`1 GB RAM`).
3. Configure UFW firewall (`22`, `80`, `443`) and disable password SSH login (`PasswordAuthentication no`).

## Phase 2: Server Stack & Laravel Setup
1. Install Nginx, PHP 8.2-FPM + required extensions (`pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json`, `bcmath`, `curl`, `fileinfo`), Composer, and Certbot.
2. Deploy `backend/` code via Git, run `composer install --no-dev --optimize-autoloader`.
3. Create `backend/.env` (`APP_ENV=production`, `APP_DEBUG=false`, `APP_URL=https://api.<your-domain>`, MySQL VPC credentials) and run `php artisan key:generate`.
4. Issue SSL certificate: `certbot --nginx -d api.<your-domain>`.

## Phase 3: MySQL Database Deployment & Backup Schedule
1. Create `zylu_employee_management` (`utf8mb4_unicode_ci`) and a dedicated least-privilege DB user.
2. Run migrations: `php artisan migrate --force`.
3. Create initial Admin account securely (via seeder or `tinker` with a strong production password—never use sample employee data in production).
4. Enable Managed MySQL daily automated backups (7–30 day retention) + weekly off-server `mysqldump` verification.
5. **Restore Procedure**: Create clean target DB → `gunzip < backup.sql.gz | mysql zylu_employee_management` → verify row counts and `/api/dashboard` health.

## Phase 4: Verification & Android Release
1. Run `php artisan config:cache`, `php artisan route:cache`, and verify `GET /up` + `POST /api/login`.
2. Sign Android release build with production `.jks` (`android/key.properties`) and `--dart-define=API_BASE_URL=https://api.<your-domain>/api`.
3. Smoke-test on physical Android device before handing over to HR.
