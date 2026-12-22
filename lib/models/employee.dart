/// Represents an employee record in the Zylu Employee Management system.
class Employee {
  const Employee({
    this.dbId,
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.designation,
    required this.department,
    this.location = 'Zylu HQ',
    required this.joiningDate,
    required this.isActive,
    this.profileImage,
    this.experienceYears,
    this.experienceDisplayOverride,
    this.isEligibleGreen,
    this.avatarVariant = 0,
  });

  /// Database primary key (`id`) from MySQL.
  final int? dbId;

  /// Unique employee code (`employee_code`, e.g. EMP001).
  final String id;
  final String name;
  final String email;
  final String phone;
  final String designation;
  final String department;
  final String location;
  final DateTime joiningDate;
  final bool isActive;
  final String? profileImage;

  /// Optional backend-calculated fields from Laravel EmployeeEligibilityService.
  final int? experienceYears;
  final String? experienceDisplayOverride;
  final bool? isEligibleGreen;
  final int avatarVariant;

  /// Exact completed calendar years since [joiningDate] (no 365-day approximation).
  int yearsOfService([DateTime? referenceDate]) {
    if (referenceDate == null && experienceYears != null) {
      return experienceYears!;
    }
    final now = referenceDate ?? DateTime.now();
    int years = now.year - joiningDate.year;
    final hasNotReachedAnniversary = now.month < joiningDate.month ||
        (now.month == joiningDate.month && now.day < joiningDate.day);
    if (hasNotReachedAnniversary) {
      years -= 1;
    }
    return years < 0 ? 0 : years;
  }

  String get experienceDisplay {
    if (experienceDisplayOverride != null) {
      return experienceDisplayOverride!;
    }
    final yrs = yearsOfService();
    return yrs == 1 ? '1 Year' : '$yrs Years';
  }

  /// Green highlight applies strictly to Active employees with > 5 completed calendar years.
  /// Uses backend `is_eligible_for_green_highlight` when present.
  bool isEligibleForGreenHighlight([DateTime? referenceDate]) {
    if (referenceDate == null && isEligibleGreen != null) {
      return isEligibleGreen!;
    }
    return isActive && yearsOfService(referenceDate) > 5;
  }

  String get formattedJoiningDate {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = joiningDate.day.toString().padLeft(2, '0');
    final month = months[joiningDate.month - 1];
    return '$day $month ${joiningDate.year}';
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'Z';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Employee copyWith({
    int? dbId,
    String? id,
    String? name,
    String? email,
    String? phone,
    String? designation,
    String? department,
    String? location,
    DateTime? joiningDate,
    bool? isActive,
    String? profileImage,
    int? experienceYears,
    String? experienceDisplayOverride,
    bool? isEligibleGreen,
    int? avatarVariant,
  }) {
    return Employee(
      dbId: dbId ?? this.dbId,
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      designation: designation ?? this.designation,
      department: department ?? this.department,
      location: location ?? this.location,
      joiningDate: joiningDate ?? this.joiningDate,
      isActive: isActive ?? this.isActive,
      profileImage: profileImage ?? this.profileImage,
      experienceYears: experienceYears ?? this.experienceYears,
      experienceDisplayOverride:
          experienceDisplayOverride ?? this.experienceDisplayOverride,
      isEligibleGreen: isEligibleGreen ?? this.isEligibleGreen,
      avatarVariant: avatarVariant ?? this.avatarVariant,
    );
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    final rawDbId = json['id'];
    final dbId = rawDbId is int ? rawDbId : int.tryParse('$rawDbId');
    final code = (json['employee_code'] ?? json['id'] ?? '').toString();
    final fullName = (json['full_name'] ?? json['name'] ?? '').toString();
    final rawJoining = json['joining_date'] ?? json['joiningDate'];
    final rawStatus =
        (json['employment_status'] ?? json['is_active'] ?? 'Active').toString();
    final active = rawStatus.toLowerCase() == 'active' ||
        rawStatus == '1' ||
        rawStatus.toLowerCase() == 'true';

    final expYears = json['experience_years'] is int
        ? json['experience_years'] as int
        : int.tryParse('${json['experience_years']}');
    final expDisplay = json['experience_display']?.toString();
    final bool? eligible = json.containsKey('is_eligible_for_green_highlight')
        ? (json['is_eligible_for_green_highlight'] == true ||
            json['is_eligible_for_green_highlight'] == 1)
        : null;

    return Employee(
      dbId: dbId,
      id: code,
      name: fullName,
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      designation: (json['designation'] ?? '').toString(),
      department: (json['department'] ?? '').toString(),
      location: (json['location'] ?? 'Zylu HQ').toString(),
      joiningDate: DateTime.parse(rawJoining.toString()),
      isActive: active,
      profileImage: json['profile_image']?.toString(),
      experienceYears: expYears,
      experienceDisplayOverride: expDisplay,
      isEligibleGreen: eligible,
      avatarVariant: (dbId ?? code.hashCode).abs() % 6,
    );
  }

  Map<String, dynamic> toJson() {
    final dateStr =
        '${joiningDate.year.toString().padLeft(4, '0')}-${joiningDate.month.toString().padLeft(2, '0')}-${joiningDate.day.toString().padLeft(2, '0')}';
    return <String, dynamic>{
      'employee_code': id,
      'full_name': name,
      'email': email,
      'phone': phone,
      'designation': designation,
      'department': department,
      'joining_date': dateStr,
      'employment_status': isActive ? 'Active' : 'Inactive',
      'profile_image': profileImage,
    };
  }
}
