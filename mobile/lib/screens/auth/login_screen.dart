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
import 'google_academic_setup_screen.dart';

enum AuthTab { signIn, register }

class LoginScreen extends StatefulWidget {
  final AuthTab initialTab;
  const LoginScreen({super.key, this.initialTab = AuthTab.signIn});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late AuthTab _activeTab;

  // Sign In Controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _obscureLoginPass = true;

  // Register Controllers
  final _regNameController = TextEditingController();
  final _regEmailController = TextEditingController();
  final _regPasswordController = TextEditingController();
  final _regBatchController = TextEditingController(text: '2024');
  final _regRoleController = TextEditingController();
  bool _obscureRegPass = true;
  String _selectedRole = 'alumni'; // 'alumni' or 'student'
  String _selectedDepartment = 'MCA';
  bool _isGoogleBusy = false;

  static const List<String> _departments = [
    'MCA',
    'BCA',
  ];

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _regNameController.dispose();
    _regEmailController.dispose();
    _regPasswordController.dispose();
    _regBatchController.dispose();
    _regRoleController.dispose();
    super.dispose();
  }

  void _syncAllPortalProviders() {
    context.read<AlumniProvider>().fetchAlumni();
    context.read<JobsProvider>().fetchJobs();
    context.read<EventsProvider>().fetchEvents();
    context.read<MemoriesProvider>().fetchMemories();
    context.read<LanguageProvider>().fetchBroadcastNotice();
  }

  Future<void> _handleLogin() async {
    final email = _loginEmailController.text.trim();
    final pass = _loginPasswordController.text;

    if (email.isEmpty || pass.isEmpty) {
      _showToast('Please enter both email and password.', isError: true);
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(email, pass);

    if (!mounted) return;

    if (success) {
      _syncAllPortalProviders();
      final isAdmin = authProvider.user?.role.toLowerCase() == 'admin';
      Navigator.of(context).pop();
      _showToast(
        isAdmin
            ? 'Executive Admin Control Center unlocked! Welcome back, MCU Administrator.'
            : 'Welcome back to MCU Alumni Portal!',
        isError: false,
      );
    } else {
      final error = authProvider.error ?? 'Invalid email or password.';
      _showToast(error, isError: true);
    }
  }

  Future<void> _handleRegister() async {
    final name = _regNameController.text.trim();
    final email = _regEmailController.text.trim();
    final pass = _regPasswordController.text;
    final batch = int.tryParse(_regBatchController.text.trim()) ?? 2024;
    final roleDetail = _regRoleController.text.trim();
    final degreeTitle = _selectedDepartment == 'MCA'
        ? 'Master of Computer Applications (MCA)'
        : 'Bachelor of Computer Applications (BCA)';
    final resolvedRoleTitle = roleDetail.isNotEmpty
        ? roleDetail
        : (_selectedRole == 'student'
            ? 'Student â€¢ Computer Science & Applications'
            : 'Software Engineer');

    if (name.isEmpty || email.isEmpty) {
      _showToast('Please fill your full name and email.', isError: true);
      return;
    }

    if (pass.length < 6) {
      _showToast('Password must be at least 6 characters.', isError: true);
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final payload = {
      'name': name,
      'email': email,
      'password': pass,
      'role': _selectedRole,
      'department': _selectedDepartment,
      'department_name': _selectedDepartment,
      'degree': degreeTitle,
      'batch_year': batch,
      'current_role': resolvedRoleTitle,
    };

    final success = await authProvider.register(payload);

    if (!mounted) return;

    if (success) {
      _syncAllPortalProviders();
      _loginEmailController.text = email;
      _loginPasswordController.text = pass;
      setState(() {
        _activeTab = AuthTab.signIn;
      });
      _showToast('Registration successful! Please sign in with your credentials.', isError: false);
    } else {
      final error = authProvider.error ?? 'Registration failed. Please try again.';
      _showToast(error, isError: true);
    }
  }

  void _completeGoogleSignIn(bool isHindi, String displayName) {
    _syncAllPortalProviders();
    Navigator.of(context).pop();
    _showToast(
      isHindi
          ? 'Google à¤¸à¥‡ à¤²à¥‰à¤—à¤¿à¤¨ à¤¸à¤«à¤²! à¤¸à¥à¤µà¤¾à¤—à¤¤ à¤¹à¥ˆ, $displayName'
          : 'Signed in with Google successfully! Welcome, $displayName',
      isError: false,
    );
  }

  Future<void> _openGoogleAcademicSetup(
    ExtractedEmailProfile extracted,
    bool isHindi,
  ) async {
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => GoogleAcademicSetupScreen(extractedProfile: extracted),
      ),
    );
    if (!mounted) return;
    if (completed == true) {
      Navigator.of(context).pop();
      _showToast(
        isHindi
            ? 'Google à¤¸à¥‡ à¤ªà¤‚à¤œà¥€à¤¯à¤¨ à¤¸à¤«à¤²! MCU à¤à¤²à¥à¤®à¤¨à¥€ à¤ªà¥‹à¤°à¥à¤Ÿà¤² à¤®à¥‡à¤‚ à¤†à¤ªà¤•à¤¾ à¤¸à¥à¤µà¤¾à¤—à¤¤ à¤¹à¥ˆà¥¤'
            : 'Registered with Google successfully! Welcome to MCU Alumni Portal.',
        isError: false,
      );
    }
  }

  Future<void> _verifyGoogleProfileAndProceed(
    ExtractedEmailProfile profile, {
    required bool isHindi,
  }) async {
    final validationError = GoogleAuthService.validateGoogleEmail(
      profile.email,
      isHindi: isHindi,
    );
    if (validationError != null) {
      _showToast(validationError, isError: true);
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.googleLogin(
      email: profile.email,
      name: profile.fullName,
      googleId: profile.googleId,
      credential: profile.credential,
      picture: profile.picture,
      mode: 'signin',
    );
    if (!mounted) return;

    if (ok) {
      _completeGoogleSignIn(
        isHindi,
        profile.fullName.isNotEmpty ? profile.fullName : profile.email,
      );
      return;
    }

    if (auth.lastGoogleAccountNotFound) {
      if (_isGoogleBusy) {
        setState(() => _isGoogleBusy = false);
      }
      await _openGoogleAcademicSetup(profile, isHindi);
      return;
    }

    _showToast(
      auth.error ??
          (isHindi
              ? 'Google à¤–à¤¾à¤¤à¤¾ à¤¸à¤¤à¥à¤¯à¤¾à¤ªà¤¨ à¤µà¤¿à¤«à¤² à¤°à¤¹à¤¾à¥¤'
              : 'Google account verification failed.'),
      isError: true,
    );
  }

  Future<void> _onTapContinueWithGoogle() async {
    if (_isGoogleBusy || context.read<AuthProvider>().isLoading) return;

    final isHindi = context.read<LanguageProvider>().isHindi;
    setState(() => _isGoogleBusy = true);

    try {
      final result = await GoogleAuthService.signInWithDefaultGoogleDialog(
        isHindi: isHindi,
      );
      if (!mounted) return;

      switch (result.status) {
        case GoogleNativeSignInStatus.success:
          await _verifyGoogleProfileAndProceed(
            result.profile!,
            isHindi: isHindi,
          );
          return;
        case GoogleNativeSignInStatus.canceled:
          return;
        case GoogleNativeSignInStatus.error:
          _showToast(
            result.message ??
                (isHindi
                    ? 'Google à¤¸à¤¾à¤‡à¤¨-à¤‡à¤¨ à¤µà¤¿à¤«à¤² à¤°à¤¹à¤¾à¥¤'
                    : 'Google Sign-In failed.'),
            isError: true,
          );
          return;
      }
    } finally {
      if (mounted && _isGoogleBusy) {
        setState(() => _isGoogleBusy = false);
      }
    }
  }

  void _showForgotPasswordSheet() {
    final forgotController = TextEditingController(text: _loginEmailController.text);
    final otpController = TextEditingController();
    final newPassController = TextEditingController();
    var otpSent = false;
    var isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Row(
                      children: [
                        Icon(Icons.lock_reset_rounded, color: AppColors.accentSaffron, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Reset Password',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.royalNavyDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      otpSent
                          ? 'Enter the 6-digit OTP sent to your email and choose a new password.'
                          : 'Enter your registered email address to receive a 6-digit OTP.',
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    _buildInputLabel('Registered Email *'),
                    const SizedBox(height: 6),
                    _buildCleanInput(
                      controller: forgotController,
                      hint: 'yourname@mcu.ac.in',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    if (otpSent) ...[
                      const SizedBox(height: 12),
                      _buildInputLabel('6-Digit Verification OTP *'),
                      const SizedBox(height: 6),
                      _buildCleanInput(
                        controller: otpController,
                        hint: 'e.g. 123456',
                        icon: Icons.pin_outlined,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      _buildInputLabel('New Password (min 6 chars) *'),
                      const SizedBox(height: 6),
                      _buildCleanInput(
                        controller: newPassController,
                        hint: 'Enter new password',
                        icon: Icons.lock_outline_rounded,
                        obscureText: true,
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final email = forgotController.text.trim();
                                if (email.isEmpty) {
                                  _showToast('Please enter your email.', isError: true);
                                  return;
                                }
                                final auth = context.read<AuthProvider>();
                                setModalState(() => isSubmitting = true);

                                if (!otpSent) {
                                  final res = await auth.forgotPassword(email);
                                  if (!ctx.mounted) return;
                                  setModalState(() => isSubmitting = false);
                                  if (res['success'] == true) {
                                    setModalState(() => otpSent = true);
                                    _showToast(
                                      res['message']?.toString() ?? 'OTP sent to $email',
                                      isError: false,
                                    );
                                  } else {
                                    _showToast(
                                      res['message']?.toString() ?? 'Failed to send OTP.',
                                      isError: true,
                                    );
                                  }
                                } else {
                                  final otp = otpController.text.trim();
                                  final newPass = newPassController.text.trim();
                                  if (otp.isEmpty || newPass.length < 6) {
                                    setModalState(() => isSubmitting = false);
                                    _showToast(
                                      'Enter valid OTP and password (min 6 chars).',
                                      isError: true,
                                    );
                                    return;
                                  }
                                  final res = await auth.resetPassword(
                                    email: email,
                                    otp: otp,
                                    newPassword: newPass,
                                  );
                                  if (!ctx.mounted) return;
                                  setModalState(() => isSubmitting = false);
                                  if (res['success'] == true) {
                                    _loginEmailController.text = email;
                                    _loginPasswordController.text = newPass;
                                    Navigator.of(ctx).pop();
                                    _showToast(
                                      res['message']?.toString() ?? 'Password reset!',
                                      isError: false,
                                    );
                                  } else {
                                    _showToast(
                                      res['message']?.toString() ?? 'Reset failed.',
                                      isError: true,
                                    );
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentSaffron,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                otpSent ? 'Verify OTP & Reset Password' : 'Send Verification OTP',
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
            );
          },
        );
      },
    );
  }

  void _showToast(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: isError ? AppColors.error : AppColors.primaryNavy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isHindi = context.watch<LanguageProvider>().isHindi;

    final isSignIn = _activeTab == AuthTab.signIn;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          isSignIn
              ? (isHindi ? 'à¤²à¥‰à¤—à¤¿à¤¨ à¤•à¤°à¥‡à¤‚' : 'Sign In')
              : (isHindi ? 'à¤¨à¤¯à¤¾ à¤ªà¤‚à¤œà¥€à¤¯à¤¨' : 'New Registration'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.glassBorder),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.skyAccent.withValues(alpha: 0.08),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.successGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'MCU Portal',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF003366),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Official Crest Logo & Clean Title
              _buildBrandHeader(isHindi),

              const SizedBox(height: 22),

              // 2. Clean Form Fields (Directly Sign In or Direct Register)
              isSignIn
                  ? _buildSignInFields(authProvider, isHindi)
                  : _buildRegisterFields(authProvider, isHindi),

              const SizedBox(height: 20),

              // 3. Clean Divider
              Row(
                children: [
                  Expanded(child: Container(height: 1, color: const Color(0xFFE2E8F0))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      isHindi ? 'à¤¯à¤¾ à¤‡à¤¸à¤•à¥‡ à¤¸à¤¾à¤¥ à¤œà¤¾à¤°à¥€ à¤°à¤–à¥‡à¤‚' : 'or continue with',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(child: Container(height: 1, color: const Color(0xFFE2E8F0))),
                ],
              ),

              const SizedBox(height: 16),

              // 4. Official Google Sign-In Button (At the Bottom of Both Sign In & Register)
              _buildGoogleSignInButton(isHindi),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Hero Brand Header (With Official MCU Emblem Logo)
  Widget _buildBrandHeader(bool isHindi) {
    final isSignIn = _activeTab == AuthTab.signIn;

    return Column(
      children: [
        // Official MCU Crest Emblem
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0284C7).withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/mcu-logo.png',
            cacheWidth: 280,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                color: AppColors.primaryNavy,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('MCU', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        Text(
          isSignIn
              ? (isHindi ? 'à¤ªà¥‚à¤°à¥à¤µ à¤›à¤¾à¤¤à¥à¤° à¤ªà¥‹à¤°à¥à¤Ÿà¤² à¤®à¥‡à¤‚ à¤ªà¥à¤°à¤µà¥‡à¤¶ à¤•à¤°à¥‡à¤‚' : 'Sign In to Alumni Portal')
              : (isHindi ? 'à¤ªà¥‚à¤°à¥à¤µ à¤›à¤¾à¤¤à¥à¤° à¤®à¤¹à¤¾à¤¸à¤‚à¤˜ à¤ªà¤‚à¤œà¥€à¤¯à¤¨' : 'Alumni Network Registration'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: AppColors.royalNavyDark,
            fontFamily: 'serif',
            letterSpacing: -0.3,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          isSignIn
              ? (isHindi
                  ? 'MCU à¤›à¤¾à¤¤à¥à¤°à¥‹à¤‚, à¤ªà¥‚à¤°à¥à¤µ à¤›à¤¾à¤¤à¥à¤°à¥‹à¤‚ à¤µ à¤¸à¤‚à¤•à¤¾à¤¯ à¤•à¤¾ à¤†à¤§à¤¿à¤•à¤¾à¤°à¤¿à¤• à¤ªà¥‹à¤°à¥à¤Ÿà¤²'
                  : 'Official portal for MCU students, alumni & faculty')
              : (isHindi
                  ? 'à¤†à¤§à¤¿à¤•à¤¾à¤°à¤¿à¤• à¤ªà¥‚à¤°à¥à¤µ à¤›à¤¾à¤¤à¥à¤° à¤ªà¥‹à¤°à¥à¤Ÿà¤² à¤¸à¥‡ à¤œà¥à¤¡à¤¼à¤¨à¥‡ à¤¹à¥‡à¤¤à¥ à¤…à¤ªà¤¨à¤¾ à¤µà¤¿à¤µà¤°à¤£ à¤­à¤°à¥‡à¤‚'
                  : 'Join the official MCU Alumni & Student network'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // Official Google Sign-In Button (Using Genuine Google Multi-Color Logo)
  Widget _buildGoogleSignInButton(bool isHindi) {
    final busy = _isGoogleBusy || context.watch<AuthProvider>().isLoading;
    final isSignUp = _activeTab == AuthTab.register;
    final buttonText = isSignUp
        ? (isHindi ? 'Google à¤¸à¥‡ à¤ªà¤‚à¤œà¥€à¤¯à¤¨ à¤•à¤°à¥‡à¤‚' : 'Sign up with Google')
        : (isHindi ? 'Google à¤•à¥‡ à¤¸à¤¾à¤¥ à¤œà¤¾à¤°à¥€ à¤°à¤–à¥‡à¤‚' : 'Continue with Google');

    return GestureDetector(
      onTap: busy ? null : _onTapContinueWithGoogle,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _isGoogleBusy
              ? [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isHindi
                        ? 'Google à¤¸à¥‡ à¤œà¥à¤¡à¤¼ à¤°à¤¹à¥‡ à¤¹à¥ˆà¤‚...'
                        : 'Connecting to Google...',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ]
              : [
                  Image.asset(
                    'assets/images/google-logo.png',
                    width: 22,
                    height: 22,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.g_mobiledata, size: 24),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    buttonText,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
        ),
      ),
    );
  }

  // Sign In Form View
  Widget _buildSignInFields(AuthProvider authProvider, bool isHindi) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputLabel(isHindi ? 'à¤ˆà¤®à¥‡à¤² à¤ªà¤¤à¤¾ à¤¯à¤¾ à¤¨à¤¾à¤®à¤¾à¤‚à¤•à¤¨ à¤¸à¤‚à¤–à¥à¤¯à¤¾ *' : 'Email Address or Enrollment No. *'),
        const SizedBox(height: 6),
        _buildCleanInput(
          controller: _loginEmailController,
          hint: 'e.g. alumni@mcu.ac.in or 18MC...',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),

        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildInputLabel(isHindi ? 'à¤ªà¤¾à¤¸à¤µà¤°à¥à¤¡ *' : 'Password *'),
            GestureDetector(
              onTap: _showForgotPasswordSheet,
              child: Text(
                isHindi ? 'à¤ªà¤¾à¤¸à¤µà¤°à¥à¤¡ à¤­à¥‚à¤² à¤—à¤?' : 'Forgot Password?',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFC4A00),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _buildCleanInput(
          controller: _loginPasswordController,
          hint: 'â€¢â€¢â€¢â€¢â€¢â€¢â€¢â€¢',
          icon: Icons.lock_outline_rounded,
          obscureText: _obscureLoginPass,
          suffix: IconButton(
            icon: Icon(
              _obscureLoginPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 20,
              color: const Color(0xFF94A3B8),
            ),
            onPressed: () => setState(() => _obscureLoginPass = !_obscureLoginPass),
          ),
        ),

        const SizedBox(height: 20),

        // 3D Saffron Jewel Sign In Button
        _buildPrimaryButton(
          label: isHindi ? 'à¤ªà¥‹à¤°à¥à¤Ÿà¤² à¤®à¥‡à¤‚ à¤ªà¥à¤°à¤µà¥‡à¤¶ à¤•à¤°à¥‡à¤‚' : 'Sign In to Portal',
          icon: Icons.login_rounded,
          isLoading: authProvider.isLoading,
          onTap: authProvider.isLoading ? null : _handleLogin,
        ),

        const SizedBox(height: 16),

        // Switch to New Registration
        Center(
          child: GestureDetector(
            onTap: () => setState(() => _activeTab = AuthTab.register),
            child: Text.rich(
              TextSpan(
                text: isHindi ? 'à¤–à¤¾à¤¤à¤¾ à¤¨à¤¹à¥€à¤‚ à¤¹à¥ˆ? ' : "Don't have an account? ",
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                children: [
                  TextSpan(
                    text: isHindi ? 'à¤¨à¤¯à¤¾ à¤ªà¤‚à¤œà¥€à¤¯à¤¨ à¤•à¤°à¥‡à¤‚' : 'New Registration',
                    style: const TextStyle(color: Color(0xFFFC4A00), fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Register Form View
  Widget _buildRegisterFields(AuthProvider authProvider, bool isHindi) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Role Selection Pill Box
        _buildInputLabel(isHindi ? 'à¤¸à¤¦à¤¸à¥à¤¯à¤¤à¤¾ à¤¶à¥à¤°à¥‡à¤£à¥€ *' : 'Affiliation Category *'),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedRole = 'alumni'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: _selectedRole == 'alumni' ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _selectedRole == 'alumni' ? const Color(0xFF0284C7) : const Color(0xFFE2E8F0),
                      width: _selectedRole == 'alumni' ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.school_rounded,
                        size: 16,
                        color: _selectedRole == 'alumni' ? const Color(0xFF0284C7) : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Alumni',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: _selectedRole == 'alumni' ? const Color(0xFF003366) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedRole = 'student'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: _selectedRole == 'student' ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _selectedRole == 'student' ? const Color(0xFF0284C7) : const Color(0xFFE2E8F0),
                      width: _selectedRole == 'student' ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_book_rounded,
                        size: 16,
                        color: _selectedRole == 'student' ? const Color(0xFF0284C7) : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Student',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: _selectedRole == 'student' ? const Color(0xFF003366) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        _buildInputLabel(isHindi ? 'à¤ªà¥‚à¤°à¤¾ à¤¨à¤¾à¤® *' : 'Full Name *'),
        const SizedBox(height: 6),
        _buildCleanInput(
          controller: _regNameController,
          hint: 'e.g. Manish Sharma',
          icon: Icons.person_outline_rounded,
        ),

        const SizedBox(height: 14),

        _buildInputLabel(isHindi ? 'à¤¯à¥‚à¤¨à¤¿à¤µà¤°à¥à¤¸à¤¿à¤Ÿà¥€ / à¤µà¥à¤¯à¤•à¥à¤¤à¤¿à¤—à¤¤ à¤ˆà¤®à¥‡à¤² *' : 'University / Personal Email *'),
        const SizedBox(height: 6),
        _buildCleanInput(
          controller: _regEmailController,
          hint: 'e.g. manish.sharma@mcu.ac.in',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),

        const SizedBox(height: 14),
        _buildInputLabel(isHindi ? 'à¤ªà¤¾à¤¸à¤µà¤°à¥à¤¡ (à¤•à¤® à¤¸à¥‡ à¤•à¤® 6 à¤…à¤•à¥à¤·à¤°) *' : 'Create Password (min. 6 chars) *'),
        const SizedBox(height: 6),
        _buildCleanInput(
          controller: _regPasswordController,
          hint: 'Create a secure password',
          icon: Icons.lock_outline_rounded,
          obscureText: _obscureRegPass,
          suffix: IconButton(
            icon: Icon(
              _obscureRegPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 20,
              color: const Color(0xFF94A3B8),
            ),
            onPressed: () => setState(() => _obscureRegPass = !_obscureRegPass),
          ),
        ),

        const SizedBox(height: 14),

        _buildInputLabel(isHindi ? 'à¤…à¤•à¤¾à¤¦à¤®à¤¿à¤• à¤µà¤¿à¤­à¤¾à¤— *' : 'Academic Department *'),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedDepartment,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.royalNavyDark),
              items: _departments.map((dept) {
                return DropdownMenuItem<String>(
                  value: dept,
                  child: Text(
                    dept,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.royalNavyDark,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedDepartment = val);
              },
            ),
          ),
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputLabel(isHindi ? 'à¤¬à¥ˆà¤š à¤µà¤°à¥à¤· *' : 'Batch Year *'),
                  const SizedBox(height: 6),
                  _buildCleanInput(
                    controller: _regBatchController,
                    hint: '2024',
                    icon: Icons.calendar_today_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputLabel(_selectedRole == 'student' ? 'Semester' : 'Role & Org'),
                  const SizedBox(height: 6),
                  _buildCleanInput(
                    controller: _regRoleController,
                    hint: _selectedRole == 'student' ? 'e.g. 4th Sem' : 'e.g. Editor @ Zee',
                    icon: _selectedRole == 'student' ? Icons.school_outlined : Icons.work_outline_rounded,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        _buildPrimaryButton(
          label: isHindi ? 'à¤ªà¤‚à¤œà¥€à¤¯à¤¨ à¤ªà¥‚à¤°à¥à¤£ à¤•à¤°à¥‡à¤‚' : 'Create Account & Join',
          icon: Icons.how_to_reg_rounded,
          isLoading: authProvider.isLoading,
          onTap: authProvider.isLoading ? null : _handleRegister,
        ),

        const SizedBox(height: 16),

        // Switch to Sign In
        Center(
          child: GestureDetector(
            onTap: () => setState(() => _activeTab = AuthTab.signIn),
            child: Text.rich(
              TextSpan(
                text: isHindi ? 'à¤ªà¤¹à¤²à¥‡ à¤¸à¥‡ à¤–à¤¾à¤¤à¤¾ à¤¹à¥ˆ? ' : 'Already have an account? ',
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                children: [
                  TextSpan(
                    text: isHindi ? 'à¤²à¥‰à¤—à¤¿à¤¨ à¤•à¤°à¥‡à¤‚' : 'Sign In',
                    style: const TextStyle(color: Color(0xFFFC4A00), fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Color(0xFF334155),
      ),
    );
  }

  Widget _buildCleanInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    bool readOnly = false,
    Widget? suffix,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: readOnly ? const Color(0xFFF1F5F9) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        readOnly: readOnly,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.royalNavyDark,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade400,
            fontWeight: FontWeight.normal,
          ),
          prefixIcon: Icon(icon, size: 18, color: const Color(0xFF64748B)),
          suffixIcon: suffix,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required IconData icon,
    required bool isLoading,
    required VoidCallback? onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF6A00),
              Color(0xFFFC4A00),
              Color(0xFFB91C1C),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFFDE68A).withValues(alpha: 0.65),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFC4A00).withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
