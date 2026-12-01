import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/alumni_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/memories_provider.dart';
import '../../services/google_auth_service.dart';

/// Step 2 Academic & Career Onboarding Screen reached after verifying a new
/// Google email — automatically pre-populates Personal Details extracted from
/// the user's Google address and validates all Academic/Career fields.
class GoogleAcademicSetupScreen extends StatefulWidget {
  final ExtractedEmailProfile extractedProfile;

  const GoogleAcademicSetupScreen({
    super.key,
    required this.extractedProfile,
  });

  @override
  State<GoogleAcademicSetupScreen> createState() =>
      _GoogleAcademicSetupScreenState();
}

class _GoogleAcademicSetupScreenState extends State<GoogleAcademicSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  final _phoneCtrl = TextEditingController();
  final _batchCtrl = TextEditingController(text: '2024');
  final _roleCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: 'Bhopal, MP');
  final _linkedinCtrl = TextEditingController();

  String _selectedRole = 'alumni'; // 'alumni' | 'student'
  String _selectedDepartment = 'MCA';
  String _selectedCampus = 'Bhopal (Main Campus)';
  bool _openToMentor = true;

  static const List<String> _departments = ['MCA', 'BCA'];
  static const List<String> _campuses = [
    'Bhopal (Main Campus)',
    'Khandwa Campus',
    'Rewa Campus',
    'Datia Campus',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.extractedProfile.fullName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _batchCtrl.dispose();
    _roleCtrl.dispose();
    _companyCtrl.dispose();
    _locationCtrl.dispose();
    _linkedinCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAcademicRegistration() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final isStudent = _selectedRole == 'student';
    final name = _nameCtrl.text.trim();
    final batchYear = int.tryParse(_batchCtrl.text.trim()) ?? (isStudent ? 2027 : 2024);
    final degree = _selectedDepartment == 'MCA'
        ? 'Master of Computer Applications (MCA)'
        : 'Bachelor of Computer Applications (BCA)';
    final roleText = _roleCtrl.text.trim();
    final companyText = _companyCtrl.text.trim();
    final currentRole = isStudent ? 'Student • $roleText' : roleText;
    final company = isStudent ? 'MCU $_selectedCampus ($companyText)' : companyText;
    final linkedinRaw = _linkedinCtrl.text.trim();

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.googleLogin(
      mode: 'signup',
      email: widget.extractedProfile.email,
      name: name,
      googleId: widget.extractedProfile.googleId,
      credential: widget.extractedProfile.credential,
      picture: widget.extractedProfile.picture,
      role: _selectedRole,
      department: _selectedDepartment,
      degree: degree,
      campus: _selectedCampus,
      batchYear: batchYear,
      currentRole: currentRole,
      company: company,
      location: _locationCtrl.text.trim(),
      linkedinUrl: linkedinRaw.isNotEmpty ? linkedinRaw : null,
      phone: _phoneCtrl.text.trim().isNotEmpty ? _phoneCtrl.text.trim() : null,
      openToMentor: isStudent ? false : _openToMentor,
    );

    if (!mounted) return;

    if (success) {
      context.read<AlumniProvider>().fetchAlumni();
      context.read<JobsProvider>().fetchJobs();
      context.read<EventsProvider>().fetchEvents();
      context.read<MemoriesProvider>().fetchMemories();
      context.read<LanguageProvider>().fetchBroadcastNotice();
      Navigator.of(context).pop(true);
    } else {
      final msg = authProvider.error ?? 'Could not complete registration. Please check connection.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w700)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = context.watch<LanguageProvider>().isHindi;
    final isSubmitting = context.watch<AuthProvider>().isLoading;
    final isStudent = _selectedRole == 'student';
    final initial = _nameCtrl.text.trim().isNotEmpty
        ? _nameCtrl.text.trim()[0].toUpperCase()
        : widget.extractedProfile.email[0].toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          isHindi ? 'शैक्षणिक एवं करियर विवरण' : 'Academic & Career Details',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.royalNavyDark,
            fontFamily: 'serif',
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFA7F3D0)),
            ),
            child: Text(
              isHindi ? 'चरण 2 / 2' : 'Step 2 of 2',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF047857),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Extracted Personal Details Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFBAE6FD)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.skyAccent.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _GoogleHeaderAvatar(
                            pictureUrl: widget.extractedProfile.picture,
                            fallbackInitial: initial,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 14,
                                      color: AppColors.successGreen,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isHindi
                                          ? 'Google खाता सत्यापित'
                                          : 'Google Account Verified',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF047857),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.extractedProfile.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.royalNavyDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                          label: isHindi ? 'पूरा नाम *' : 'Full Name *',
                          hint: 'e.g. Rahul Sharma',
                          icon: Icons.person_outline_rounded,
                        ),
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.length < 2) {
                            return isHindi
                                ? 'कृपया कम से कम 2 अक्षरों का नाम दर्ज करें।'
                                : 'Full name must be at least 2 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: _inputDecoration(
                          label: isHindi ? 'मोबाइल नंबर (वैकल्पिक)' : 'Phone Number (Optional)',
                          hint: 'e.g. 9876543210',
                          icon: Icons.phone_outlined,
                        ),
                        validator: (val) {
                          final digits = (val ?? '').replaceAll(RegExp(r'\D'), '');
                          if ((val ?? '').trim().isNotEmpty && digits.length < 10) {
                            return isHindi
                                ? 'कृपया मान्य 10 अंकों का मोबाइल नंबर दर्ज करें।'
                                : 'Enter a valid 10-digit phone number.';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // 2. Academic & Career Section Header
                Text(
                  isHindi ? 'शैक्षणिक विवरण *' : 'Academic Section *',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.royalNavyDark,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 10),

                // Category Selector (Alumni vs Student)
                Row(
                  children: [
                    Expanded(
                      child: _RoleOptionCard(
                        title: isHindi ? 'पूर्व छात्र (Alumni)' : 'Alumni',
                        icon: Icons.school_rounded,
                        selected: !isStudent,
                        onTap: () => setState(() {
                          _selectedRole = 'alumni';
                          _batchCtrl.text = '2024';
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _RoleOptionCard(
                        title: isHindi ? 'वर्तमान छात्र (Student)' : 'Student',
                        icon: Icons.menu_book_rounded,
                        selected: isStudent,
                        onTap: () => setState(() {
                          _selectedRole = 'student';
                          _batchCtrl.text = '2027';
                        }),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Program & Batch Year
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedDepartment,
                        decoration: _inputDecoration(
                          label: isHindi ? 'विभाग / डिग्री *' : 'Program *',
                          hint: 'MCA / BCA',
                          icon: Icons.school_outlined,
                        ),
                        items: _departments
                            .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedDepartment = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: _batchCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          label: isHindi ? 'बैच वर्ष *' : 'Batch Year *',
                          hint: isStudent ? '2027' : '2024',
                          icon: Icons.calendar_today_outlined,
                        ),
                        validator: (val) {
                          final y = int.tryParse((val ?? '').trim());
                          if (y == null || y < 1990 || y > 2032) {
                            return isHindi ? 'मान्य वर्ष (1990–2032)' : 'Valid year (1990–2032)';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: _selectedCampus,
                  isExpanded: true,
                  decoration: _inputDecoration(
                    label: isHindi ? 'MCU परिसर *' : 'MCU Campus *',
                    hint: 'Select Campus',
                    icon: Icons.account_balance_outlined,
                  ),
                  items: _campuses
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCampus = val);
                  },
                ),

                const SizedBox(height: 14),

                TextFormField(
                  controller: _roleCtrl,
                  decoration: _inputDecoration(
                    label: isStudent
                        ? (isHindi ? 'लक्ष्य डोमेन / रुचि *' : 'Target Tech Domain *')
                        : (isHindi ? 'वर्तमान पद (Role) *' : 'Current Role / Designation *'),
                    hint: isStudent
                        ? 'e.g. Full Stack Web Development'
                        : 'e.g. Software Engineer',
                    icon: Icons.work_outline_rounded,
                  ),
                  validator: (val) {
                    if ((val ?? '').trim().isEmpty) {
                      return isStudent
                          ? 'Please enter your target career domain.'
                          : 'Please enter your current role or designation.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _companyCtrl,
                  decoration: _inputDecoration(
                    label: isStudent
                        ? (isHindi ? 'वर्तमान सेमेस्टर *' : 'Current Semester *')
                        : (isHindi ? 'कंपनी / संस्थान *' : 'Company / Organization *'),
                    hint: isStudent ? 'e.g. 3rd Semester' : 'e.g. Infosys / TCS',
                    icon: isStudent ? Icons.menu_book_outlined : Icons.business_outlined,
                  ),
                  validator: (val) {
                    if ((val ?? '').trim().isEmpty) {
                      return isStudent
                          ? 'Please enter your current semester.'
                          : 'Please enter your company or organization.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _locationCtrl,
                  decoration: _inputDecoration(
                    label: isHindi ? 'शहर / स्थान *' : 'City / Location *',
                    hint: 'e.g. Bhopal, MP',
                    icon: Icons.location_on_outlined,
                  ),
                  validator: (val) {
                    if ((val ?? '').trim().isEmpty) {
                      return 'Please enter your city/location.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _linkedinCtrl,
                  keyboardType: TextInputType.url,
                  decoration: _inputDecoration(
                    label: isStudent
                        ? 'LinkedIn URL (Optional)'
                        : (isHindi ? 'LinkedIn प्रोफ़ाइल लिंक *' : 'LinkedIn Profile URL *'),
                    hint: 'https://linkedin.com/in/your-name',
                    icon: Icons.link_rounded,
                  ),
                  validator: (val) {
                    final v = (val ?? '').trim().toLowerCase();
                    if (!isStudent && v.isEmpty) {
                      return 'LinkedIn profile URL is required for Alumni verification.';
                    }
                    if (v.isNotEmpty && !v.contains('linkedin.com/')) {
                      return 'Enter a valid LinkedIn URL (e.g. linkedin.com/in/username).';
                    }
                    return null;
                  },
                ),

                if (!isStudent) ...[
                  const SizedBox(height: 10),
                  SwitchListTile(
                    value: _openToMentor,
                    onChanged: (v) => setState(() => _openToMentor = v),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    activeTrackColor: AppColors.successGreen,
                    title: Text(
                      isHindi
                          ? 'जूनियर्स को मेंटरशिप देने के लिए तैयार'
                          : 'Open to Mentor MCU Juniors & Students',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.royalNavyDark,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: isSubmitting ? null : _submitAcademicRegistration,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentSaffron,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
                    label: Text(
                      isSubmitting
                          ? (isHindi ? 'पंजीयन हो रहा है...' : 'Completing Registration...')
                          : (isHindi ? 'पंजीयन पूर्ण करें और प्रवेश करें' : 'Complete Academic Setup & Join'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 18, color: AppColors.primaryNavy),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    );
  }
}

class _RoleOptionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF0284C7) : const Color(0xFFCBD5E1),
            width: selected ? 1.6 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? const Color(0xFF0284C7) : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: selected ? AppColors.royalNavyDark : const Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleHeaderAvatar extends StatelessWidget {
  final String? pictureUrl;
  final String fallbackInitial;

  const _GoogleHeaderAvatar({
    required this.pictureUrl,
    required this.fallbackInitial,
  });

  @override
  Widget build(BuildContext context) {
    final url = pictureUrl?.trim() ?? '';
    final fallback = CircleAvatar(
      radius: 22,
      backgroundColor: AppColors.royalNavyDark,
      child: Text(
        fallbackInitial,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
      ),
    );

    if (url.isEmpty) return fallback;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.successGreen, width: 2),
      ),
      child: ClipOval(
        child: Image.network(
          url,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}
