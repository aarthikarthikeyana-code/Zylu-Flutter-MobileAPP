# Zylu Employee Management — Server Configuration (`ZYLU_SERVER_CONFIGURATION.md`)

## Server Configuration Status: **NOT CONFIGURED (Awaiting Server Access)**

Target production configuration ready to apply once SSH access is provided:
- **OS**: Ubuntu 24.04 LTS
- **Web Server**: Nginx + PHP 8.2-FPM (`pdo_mysql`, `mbstring`, `openssl`, `tokenizer`, `xml`, `ctype`, `json`, `bcmath`, `curl`, `fileinfo`)
- **SSL**: Let's Encrypt via Certbot (HTTPS enforced)
- **Firewall (UFW)**: `22/tcp` (SSH key-only), `80/tcp`, `443/tcp`
- **Laravel `.env`**: `APP_ENV=production`, `APP_DEBUG=false`, `APP_URL=https://<api-domain>`
- **Database**: MySQL 8.0+ (`zylu_employee_management`) over private VPC / localhost
