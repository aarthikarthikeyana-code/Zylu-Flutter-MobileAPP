import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/zylu_theme.dart';
import '../core/utils/country_phone.dart';
import '../models/employee.dart';
import '../services/employee_api_service.dart';
import '../state/employee_store.dart';
import '../widgets/zylu_3d_widgets.dart';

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
  CountryPhone _selectedCountry = CountryPhoneData.india;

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
    final parsedPhone = CountryPhoneData.parse(existing?.phone);
    _selectedCountry = parsedPhone.country;
    _phoneController = TextEditingController(text: parsedPhone.localDigits);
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

  Future<void> _pickCountry() async {
    String query = '';
    final selected = await showModalBottomSheet<CountryPhone>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ZyluColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final q = query.trim().toLowerCase();
            final filtered = CountryPhoneData.countries.where((c) {
              if (q.isEmpty) return true;
              return c.name.toLowerCase().contains(q) ||
                  c.dialCode.toLowerCase().contains(q) ||
                  c.isoCode.toLowerCase().contains(q);
            }).toList();

            return DraggableScrollableSheet(
              initialChildSize: 0.72,
              minChildSize: 0.45,
              maxChildSize: 0.9,
              expand: false,
              builder: (context, scrollController) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: ZyluColors.borderLight,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Select Country Code',
                        style: TextStyle(
                          color: ZyluColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: false,
                        decoration: const InputDecoration(
                          hintText: 'Search country or dial code...',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                        onChanged: (val) => setModalState(() => query = val),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                                child: Text(
                                  'No matching countries',
                                  style: TextStyle(
                                    color: ZyluColors.textSecondary,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) => const Divider(
                                  height: 1,
                                  color: ZyluColors.borderLight,
                                ),
                                itemBuilder: (context, index) {
                                  final c = filtered[index];
                                  final isSelected =
                                      c.isoCode == _selectedCountry.isoCode;
                                  return ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    leading: Text(
                                      c.flag,
                                      style: const TextStyle(fontSize: 22),
                                    ),
                                    title: Text(
                                      c.name,
                                      style: TextStyle(
                                        color: ZyluColors.textPrimary,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          c.dialCode,
                                          style: TextStyle(
                                            color: isSelected
                                                ? ZyluColors.primaryRed
                                                : ZyluColors.textSecondary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (isSelected) ...[
                                          const SizedBox(width: 6),
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: ZyluColors.primaryRed,
                                            size: 18,
                                          ),
                                        ],
                                      ],
                                    ),
                                    onTap: () => Navigator.pop(context, c),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedCountry = selected;
        final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
        if (digits.length > selected.maxLength) {
          _phoneController.text = digits.substring(0, selected.maxLength);
        }
      });
    }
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
      phone: _selectedCountry.toE164(_phoneController.text.trim()),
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
      body: ZyluBackdrop(
        blushHeight: 220,
        child: Form(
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

                  Zylu3DCard(
                    enableTilt: false,
                    borderRadius: 22,
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                    boxShadow: ZyluShadows.card,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: _pickCountry,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: ZyluColors.surfaceLight,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: ZyluColors.borderLight),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedCountry.flag,
                                style: const TextStyle(fontSize: 18),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _selectedCountry.dialCode,
                                style: const TextStyle(
                                  color: ZyluColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: ZyluColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(
                              _selectedCountry.maxLength,
                            ),
                          ],
                          decoration: InputDecoration(
                            hintText: _selectedCountry.exampleHint.isNotEmpty
                                ? 'e.g. ${_selectedCountry.exampleHint}'
                                : 'Enter mobile number',
                            prefixIcon: const Icon(Icons.phone_outlined),
                          ),
                          validator: _selectedCountry.validateLocalNumber,
                        ),
                      ),
                    ],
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
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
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
