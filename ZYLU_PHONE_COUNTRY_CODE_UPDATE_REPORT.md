# Zylu Employee Management — Phone Country Code Update Report (`ZYLU_PHONE_COUNTRY_CODE_UPDATE_REPORT.md`)

## 1. Summary of Changes
- Created `lib/core/utils/country_phone.dart` (`CountryPhone`, `CountryPhoneData`) with **India (`+91`, 10 digits, starts with 6–9)** as default and 24 supported countries (`US +1`, `GB +44`, `AE +971`, `SG +65`, `AU +61`, `CA +1`, `DE +49`, `FR +33`, `SA +966`, `QA +974`, `MY +60`, `LK +94`, `BD +880`, `NP +977`, `JP +81`, `KR +82`, `CN +86`, `BR +55`, `ZA +27`, `NL +31`, `IT +39`, `ES +34`, `ID +62`).
- Updated `lib/screens/add_employee_screen.dart` (both **Add Employee** and **Edit Employee**):
  - Added a tappable country code selector (`🇮🇳 +91 ⌄`) matching Zylu's `#F5F6F8` input styling.
  - Added a searchable modal bottom sheet (`Search country or dial code...`) filtering by country name, ISO code, or dial code.
  - Enforced `FilteringTextInputFormatter.digitsOnly` and `LengthLimitingTextInputFormatter(_selectedCountry.maxLength)` so letters, invalid symbols, and extra digits cannot be entered.
  - Validated number length per selected country's rules and submitted numbers in **E.164 format** (`+919876543210`, `+971501234567`, etc.).
  - Added `CountryPhoneData.parse(...)` so existing employee records (`+91 9876543210`, `+919876543210`, `+971501234567`, etc.) populate the matching country code and local digits in Edit Employee.

## 2. Backend & Existing Data Compatibility
- Verified against `backend/app/Http/Requests/StoreEmployeeRequest.php`, `UpdateEmployeeRequest.php` (`regex:/^[0-9+\-\s()]{10,25}$/`), and MySQL `phone VARCHAR(30)` — E.164 strings are 100% compatible with existing employee records.
