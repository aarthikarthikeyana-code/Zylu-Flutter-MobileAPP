# Zylu Employee Management — Deployment & Recovery Checklist (`ZYLU_DEPLOYMENT_CHECKLIST.md`)

## 1. Pre-Deployment Backend & MySQL Checklist
- [ ] Provision production server with **PHP 8.2+**, **Composer**, **MySQL 8.0+**, and **HTTPS/TLS** (Nginx/Apache + Let's Encrypt).
- [ ] Create MySQL database `zylu_employee_management` (`utf8mb4_unicode_ci`) and dedicated least-privilege MySQL user.
- [ ] Configure `backend/.env`: `APP_ENV=production`, `APP_DEBUG=false`, `APP_URL=https://<api-domain>`, and strong `APP_KEY` (`php artisan key:generate`).
- [ ] Add `throttle:5,1` on `/api/login` in `backend/routes/api.php` and restrict `allowed_origins` in `backend/config/cors.php`.
- [ ] Run `composer install --no-dev --optimize-autoloader`, `php artisan migrate --force`, `php artisan config:cache`, `php artisan route:cache`.
- [ ] Run `php artisan test` in staging before production cutover.

## 2. Backup & Recovery Strategy
- **MySQL Automated Daily Backup**:
  - Schedule daily `mysqldump --single-transaction --routines --triggers zylu_employee_management | gzip > backup_YYYYMMDD.sql.gz` to off-server encrypted storage (retain 30 days).
- **Source & Config Backup**:
  - Tag release commits in Git; back up encrypted `.env` and Android release keystore in a secure vault (never commit to Git).
- **Restoration & Rollback Plan**:
  - On failed migration/deployment: restore latest `backup_YYYYMMDD.sql.gz` via `gunzip < backup.sql.gz | mysql zylu_employee_management`, check out previous Git release tag, and clear Laravel caches (`php artisan optimize:clear`).

## 3. Recommended Deployment Sequence
1. Provision MySQL & daily backup cron.
2. Deploy Laravel backend to staging, run migrations + `php artisan test`.
3. Update Android `applicationId`, launcher icon, app label, release keystore, and remove `usesCleartextTraffic`.
4. Build signed release AAB/APK with `--dart-define=API_BASE_URL=https://<api-domain>/api` and smoke-test on physical Android device (`I2305`).
5. Promote to production after final sign-off.
