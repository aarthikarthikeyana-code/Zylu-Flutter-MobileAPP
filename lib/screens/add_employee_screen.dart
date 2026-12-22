import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/zylu_theme.dart';
import '../models/employee.dart';
import '../services/employee_api_service.dart';
import '../state/employee_store.dart';

/// Screen 5: Clean Add / Edit Employee form with Zylu styling & validation.
class AddEmployeeScreen extends StatefulWidget {
  const AddEmployeeScreen({
    super.key,
    required this.store,
    this.existingEmployee,
  });

  final EmployeeStore store;
  final Employee? existingEmployee;

  @override
  State<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  String? _designation;
  String? _department;
  String _location = 'Chennai';
  DateTime? _joiningDate;
  bool _isActive = true;
  bool _isSubmitting = false;

  static const List<String> _designations = <String>[
    'Flutter Developer',
    'UI/UX Designer',
    'Backend Developer',
    'DevOps Engineer',
    'QA Engineer',
    'Tech Lead',
    'Product Manager',
    'HR Specialist',
  ];

  static const List<String> _departments = <String>[
    'Mobile Development',
    'IT',
    'Design',
    'Cloud',
    'QA',
    'Engineering',
    'Product',
    'People Ops',
  ];

  static const List<String> _locations = <String>[
    'Chennai',
    'Bangalore',
    'Coimbatore',
    'Hyderabad',
  ];

  bool get _isEditing => widget.existingEmployee != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingEmployee;
    _codeController = TextEditingController(
      text: existing?.id ?? widget.store.generateNextId(),
    );
    _nameController = TextEditingController(text: existing?.name ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _designation = existing?.designation;
    _department = existing?.department;
    _location = existing?.location ?? 'Chennai';
    _joiningDate = existing?.joiningDate;
    _isActive = existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickJoiningDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(2000),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ZyluColors.primaryRed,
              onPrimary: Colors.white,
              onSurface: ZyluColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _joiningDate = picked);
    }
  }

  String _formatDate(DateTime date) {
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
    final day = date.day.toString().padLeft(2, '0');
    return '$day ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_joiningDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a joining date.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final existing = widget.existingEmployee;
    final employee = Employee(
      dbId: existing?.dbId,
      id: _codeController.text.trim(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      designation: _designation ?? _designations.first,
      department: _department ?? _departments.first,
      location: _location,
      joiningDate: _joiningDate!,
      isActive: _isActive,
      profileImage: existing?.profileImage,
      avatarVariant:
          existing?.avatarVariant ?? (widget.store.totalCount % 6),
    );

    try {
      if (_isEditing) {
        await widget.store.updateEmployee(employee);
      } else {
        await widget.store.addEmployee(employee);
      }

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? '${employee.name} updated successfully.'
                : '${employee.name} (${employee.id}) added.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      final detail = e.fieldErrors.isNotEmpty
          ? e.fieldErrors.values.join('\n')
          : e.message;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(detail),
          backgroundColor: ZyluColors.primaryRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZyluColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_isEditing ? 'Edit Employee' : 'Add Employee'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  // Top 3D Briefcase + ID Card Illustration
                  Center(
                    child: SizedBox(
                      height: 118,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Image.asset(
                            'assets/images/add_employee_3d.jpg',
                            height: 112,
                            fit: BoxFit.contain,
                            colorBlendMode: BlendMode.multiply,
                            color: Colors.white,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.work_outline_rounded,
                              size: 80,
                              color: ZyluColors.textPrimary,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 8,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: const BoxDecoration(
                                color: ZyluColors.textPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _isEditing ? Icons.edit_rounded : Icons.add,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Employee Code', requiredField: true),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'e.g. EMP011',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) return 'Employee code is required';
                      if (!RegExp(r'^[A-Za-z0-9\-_]{3,20}$').hasMatch(text)) {
                        return 'Use 3–20 letters or numbers (e.g. EMP011)';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Full Name', requiredField: true),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Enter full name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) return 'Full name is required';
                      if (text.length < 2 || !RegExp(r'[A-Za-z]').hasMatch(text)) {
                        return 'Enter a valid full name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Email', requiredField: true),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'Enter email address',
                      prefixIcon: Icon(Icons.mail_outline_rounded),
                    ),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) return 'Email is required';
                      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                      if (!emailRegex.hasMatch(text)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Phone Number', requiredField: true),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[0-9+\-\s()]'),
                      ),
                    ],
                    decoration: const InputDecoration(
                      hintText: 'e.g. +91 9876543210',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) return 'Phone number is required';
                      if (!RegExp(r'^[0-9+\-\s()]+$').hasMatch(text)) {
                        return 'Only digits and + - ( ) allowed';
                      }
                      final digits = text.replaceAll(RegExp(r'\D'), '');
                      if (digits.length < 10 || digits.length > 15) {
                        return 'Enter a valid 10-digit mobile number';
                      }
                      if (digits.length == 10 &&
                          !RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
                        return 'Mobile number must start with 6, 7, 8, or 9';
                      }
                      if (digits.length == 12 &&
                          digits.startsWith('91') &&
                          !RegExp(r'^91[6-9]\d{9}$').hasMatch(digits)) {
                        return 'Enter a valid +91 mobile number';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Designation'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _designation,
                    hint: const Text('Select designation'),
                    items: {
                      ..._designations,
                      if (_designation != null) _designation!,
                    }
                        .map(
                          (d) => DropdownMenuItem(value: d, child: Text(d)),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _designation = val),
                    validator: (v) =>
                        v == null ? 'Please select a designation' : null,
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Department'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _department,
                    hint: const Text('Select department'),
                    items: {
                      ..._departments,
                      if (_department != null) _department!,
                    }
                        .map(
                          (d) => DropdownMenuItem(value: d, child: Text(d)),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _department = val),
                    validator: (v) =>
                        v == null ? 'Please select a department' : null,
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Location'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _location,
                    items: {
                      ..._locations,
                      _location,
                    }
                        .map(
                          (loc) =>
                              DropdownMenuItem(value: loc, child: Text(loc)),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _location = val);
                    },
                  ),

                  const SizedBox(height: 14),

                  const _FieldLabel(label: 'Joining Date', requiredField: true),
                  const SizedBox(height: 6),
                  FormField<DateTime>(
                    initialValue: _joiningDate,
                    validator: (_) => _joiningDate == null
                        ? 'Please select a joining date'
                        : null,
                    builder: (field) {
                      return InkWell(
                        onTap: () async {
                          await _pickJoiningDate();
                          field.didChange(_joiningDate);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            errorText: field.errorText,
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 19,
                            ),
                          ),
                          child: Text(
                            _joiningDate == null
                                ? 'Select date'
                                : _formatDate(_joiningDate!),
                            style: TextStyle(
                              color: _joiningDate == null
                                  ? ZyluColors.textMuted
                                  : ZyluColors.textPrimary,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  const _FieldLabel(label: 'Employment Status'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _StatusRadioOption(
                        label: 'Active',
                        selected: _isActive,
                        onTap: () => setState(() => _isActive = true),
                      ),
                      const SizedBox(width: 24),
                      _StatusRadioOption(
                        label: 'Inactive',
                        selected: !_isActive,
                        onTap: () => setState(() => _isActive = false),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Bottom Cancel / Save Bar
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: ZyluColors.background,
                  border: Border(
                    top: BorderSide(color: ZyluColors.borderLight),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: ZyluColors.surfaceLight,
                          foregroundColor: ZyluColors.textPrimary,
                          side: const BorderSide(color: ZyluColors.borderLight),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _save,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isEditing ? 'Update Employee' : 'Save Employee',
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.label,
    this.requiredField = false,
  });

  final String label;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: ZyluColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
        children: requiredField
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: ZyluColors.primaryRed),
                ),
              ]
            : const [],
      ),
    );
  }
}

class _StatusRadioOption extends StatelessWidget {
  const _StatusRadioOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? ZyluColors.primaryRed
                      : ZyluColors.textMuted,
                  width: selected ? 6 : 1.8,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: ZyluColors.textPrimary,
                fontSize: 14.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
