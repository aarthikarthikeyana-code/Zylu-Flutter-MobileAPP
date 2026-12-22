# Final Run Instructions (`FINAL_RUN_INSTRUCTIONS.md`)

## 1. Start PHP Laravel + MySQL Backend
On a machine with **PHP 8.2+**, **Composer**, and **MySQL 8.0+**:
```powershell
cd backend
composer install
copy .env.example .env
php artisan key:generate
```
Configure `DB_DATABASE=zylu_employee_management` in `.env`, then run:
```powershell
php artisan migrate --seed
php artisan test
php artisan serve --host=0.0.0.0 --port=8000
```

## 2. Run Flutter App on Physical Android Device (`I2305`)
Ensure the Android phone and PC are on the same Wi-Fi network (replace `192.168.1.7` if your PC LAN IP changes):
```powershell
$env:Path = "C:\Users\Admin\Downloads\flutter_windows_3.50.4-stable\flutter\bin;" + $env:Path
flutter run -d 10BEA511UQ0015J --dart-define=API_BASE_URL=http://192.168.1.7:8000/api
```

## 3. Run on Android Emulator
```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

## 4. Build Standalone Release APK
```powershell
flutter build apk --release --dart-define=API_BASE_URL=http://192.168.1.7:8000/api
```
