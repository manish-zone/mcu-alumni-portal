import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/alumni_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/memories_provider.dart';
import '../../widgets/smart_avatar.dart';
import '../auth/login_screen.dart';
import 'admin_panel_sheet.dart';
import 'profile_actions_sheets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _loadedEmail;
  int _receivedAppsCount = 0;
  int _myAppsCount = 0;
  int _receivedMentorCount = 0;
  int _myMentorCount = 0;

  Future<void> _loadPortalBadges() async {
    final authProv = context.read<AuthProvider>();
    final user = authProv.user;
    if (!authProv.isAuthenticated || user == null) return;

    final jobsProv = context.read<JobsProvider>();
    final alumniProv = context.read<AlumniProvider>();
    final roleLower = user.role.toLowerCase();
    final isStudent = roleLower == 'student';
    final isAdmin = roleLower == 'admin';

    try {
      final results = await Future.wait([
        jobsProv.fetchApplications(role: 'applicant', email: user.email),
        isStudent
            ? Future.value(<Map<String, dynamic>>[])
            : jobsProv.fetchApplications(
                role: isAdmin ? 'admin' : 'alumni',
                email: isAdmin ? null : user.email,
              ),
        alumniProv.fetchMyMentorshipRequests(role: 'mentee', email: user.email),
        isStudent
            ? Future.value(<Map<String, dynamic>>[])
            : alumniProv.fetchMyMentorshipRequests(
                role: isAdmin ? 'admin' : 'mentor',
                email: isAdmin ? null : user.email,
              ),
      ]);
      if (!mounted) return;
      setState(() {
        _myAppsCount = results[0].length;
        _receivedAppsCount = results[1].length;
        _myMentorCount = results[2].length;
        _receivedMentorCount = results[3].length;
      });
    } catch (_) {}
  }

  Widget _buildMenuActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    int badgeCount = 0,
    Color badgeColor = AppColors.accentSaffron,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0)
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$badgeCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }

  String _membershipStatusLabel(UserModel user, bool isHindi) {
    final role = user.role.toLowerCase();
    if (role == 'admin') {
      return isHindi ? 'एडमिनिस्ट्रेटर' : 'Portal Administrator';
    }
    if (role == 'student') {
      return isHindi ? 'वर्तमान MCU छात्र' : 'Current MCU Student';
    }
    if (user.isVerified) {
      return isHindi ? 'सत्यापित पूर्व छात्र' : 'Verified Alumnus';
    }
    return isHindi ? 'सत्यापन लंबित' : 'Pending Verification';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final jobsProvider = context.watch<JobsProvider>();
    final isHindi = context.watch<LanguageProvider>().isHindi;
    final user = authProvider.user;

    if (!authProvider.isAuthenticated || user == null) {
      _loadedEmail = null;
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          titleSpacing: 16,
          title: Row(
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: Image.asset(
                  'assets/images/mcu-logo.png',
                  cacheWidth: 160,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'MCU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Flexible(
                child: Text(
                  'Member Account',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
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
                        'Official Network',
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
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. Official MCU Crest Logo (Original University Logo)
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.skyAccent.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/mcu-logo.png',
                    cacheWidth: 280,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.school_rounded,
                      size: 64,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Join the Official MCU Network',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.royalNavyDark,
                    fontFamily: 'serif',
                    letterSpacing: -0.2,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Sign in or register with your university alumni credentials to apply for jobs, connect with batchmates, and post year memories.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 26),

                // 2. Sign In Button (3D Saffron Jewel Button)
                SizedBox(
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
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(initialTab: AuthTab.signIn),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.login_rounded, size: 18, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Sign In to Account',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // 3. New Registration Button (3D Royal Navy Button)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF003366),
                          Color(0xFF002244),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFDE68A).withValues(alpha: 0.55),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.royalNavyDark.withValues(alpha: 0.25),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(initialTab: AuthTab.register),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_add_alt_1_rounded, size: 18, color: Color(0xFFFDE68A)),
                          SizedBox(width: 8),
                          Text(
                            'New Registration',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // 4. Continue with Google Button (With Original Google Logo)
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(initialTab: AuthTab.signIn),
                      ),
                    );
                  },
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/google-logo.png',
                          width: 20,
                          height: 20,
                          errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, size: 24),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Continue with Google',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E293B),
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

    if (_loadedEmail != user.email) {
      _loadedEmail = user.email;
      Future.microtask(_loadPortalBadges);
    }

    final roleLower = user.role.toLowerCase();
    final isAdmin = roleLower == 'admin';
    final isStudent = roleLower == 'student';
    final myPostedJobsCount =
        jobsProvider.jobsPostedBy(userId: user.id, userName: user.name).length;
    final totalMentorshipCount = _receivedMentorCount + _myMentorCount;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHindi ? 'मेरा पोर्टल एवं सदस्यता' : 'My Portal & Membership'),
      ),
      body: RefreshIndicator(
        color: AppColors.accentSaffron,
        onRefresh: () async {
          final langProv = context.read<LanguageProvider>();
          final alumniProv = context.read<AlumniProvider>();
          final eventsProv = context.read<EventsProvider>();
          final memProv = context.read<MemoriesProvider>();
          await authProvider.refreshProfile();
          await langProv.fetchBroadcastNotice();
          await alumniProv.fetchAlumni();
          await eventsProv.fetchEvents();
          await memProv.fetchMemories();
          await jobsProvider.fetchJobs();
          await _loadPortalBadges();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Membership Badge Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryNavy.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: Text(
                            'MAKHANLAL CHATURVEDI UNIVERSITY',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentSaffron,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user.role.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        SmartAvatar(
                          imageUrl: user.avatarUrl,
                          name: user.name,
                          subtitle: user.currentRole != null && user.currentRole!.isNotEmpty
                              ? '${user.currentRole}${user.company != null && user.company!.isNotEmpty ? " • ${user.company}" : ""}'
                              : user.email,
                          radius: 30,
                          backgroundColor: Colors.white24,
                          textColor: Colors.white,
                          fontSize: 22,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: Colors.white70),
                              ),
                              if (user.currentRole != null && user.currentRole!.isNotEmpty)
                                Text(
                                  '${user.currentRole}${user.company != null && user.company!.isNotEmpty ? " • ${user.company}" : ""}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Batch of ${user.batchYear ?? 2020}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified, size: 14, color: AppColors.goldAccent),
                            const SizedBox(width: 4),
                            Text(
                              _membershipStatusLabel(user, isHindi),
                              style: const TextStyle(
                                color: AppColors.goldAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  isHindi ? 'पोर्टल कार्यक्षेत्र' : 'Portal Workspace',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.royalNavyDark,
                    fontFamily: 'serif',
                  ),
                ),
              ),

              // Website-Parity Interactive Post-Login Actions
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    _buildMenuActionTile(
                      icon: Icons.edit_outlined,
                      iconColor: AppColors.primaryNavy,
                      title: isHindi ? 'प्रोफ़ाइल एवं फ़ोटो संपादित करें' : 'Edit Profile & Photo',
                      subtitle: isHindi
                          ? 'पद, कंपनी, बायो, कौशल व मेंटर स्थिति बदलें'
                          : 'Update bio, skills, photo, LinkedIn & mentor status',
                      onTap: () => showEditProfileSheet(context, isHindi: isHindi),
                    ),
                    if (!isStudent) ...[
                      const Divider(height: 1),
                      _buildMenuActionTile(
                        icon: Icons.add_business_outlined,
                        iconColor: AppColors.accentSaffron,
                        title: isHindi ? 'रोजगार अवसर पोस्ट करें' : 'Post an Opportunity',
                        subtitle: isHindi
                            ? 'छात्रों व पूर्व छात्रों के लिए रेफरल जोड़ें'
                            : 'Publish jobs or internships for the MCU network',
                        onTap: () => showPostAndManageJobsSheet(
                          context,
                          isHindi: isHindi,
                          initialTab: 0,
                          onChanged: _loadPortalBadges,
                        ),
                      ),
                      const Divider(height: 1),
                      _buildMenuActionTile(
                        icon: Icons.work_history_outlined,
                        iconColor: AppColors.royalNavyDark,
                        title: isHindi
                            ? 'मेरे पोस्ट किए गए अवसर व प्रबंधन'
                            : 'My Posted Jobs & Management',
                        subtitle: isHindi
                            ? 'अपने द्वारा पोस्ट किए गए अवसर देखें व हटाएं'
                            : 'Review or remove opportunities published by you',
                        badgeCount: myPostedJobsCount,
                        badgeColor: AppColors.royalNavyDark,
                        onTap: () => showPostAndManageJobsSheet(
                          context,
                          isHindi: isHindi,
                          initialTab: 1,
                          onChanged: _loadPortalBadges,
                        ),
                      ),
                      const Divider(height: 1),
                      _buildMenuActionTile(
                        icon: Icons.move_to_inbox_outlined,
                        iconColor: AppColors.accentSaffron,
                        title: isHindi ? 'प्राप्त छात्र रेफरल आवेदन' : 'Received Applications',
                        subtitle: isHindi
                            ? 'छात्रों के आवेदन समीक्षा, रेफर या अस्वीकृत करें'
                            : 'Review, refer or decline incoming candidate applications',
                        badgeCount: _receivedAppsCount,
                        badgeColor: AppColors.accentSaffron,
                        onTap: () => showApplicationsSheet(
                          context,
                          isHindi: isHindi,
                          initialTab: 0,
                          onUpdated: _loadPortalBadges,
                        ),
                      ),
                    ],
                    const Divider(height: 1),
                    _buildMenuActionTile(
                      icon: Icons.assignment_turned_in_outlined,
                      iconColor: AppColors.info,
                      title: isHindi ? 'मेरे रोजगार आवेदन' : 'My Applied Jobs',
                      subtitle: isHindi
                          ? 'अपने द्वारा भेजे गए रेफरल आवेदनों की स्थिति देखें'
                          : 'Track or withdraw your submitted job referral requests',
                      badgeCount: _myAppsCount,
                      badgeColor: AppColors.info,
                      onTap: () => showApplicationsSheet(
                        context,
                        isHindi: isHindi,
                        initialTab: isStudent ? 0 : 1,
                        onUpdated: _loadPortalBadges,
                      ),
                    ),
                    const Divider(height: 1),
                    _buildMenuActionTile(
                      icon: Icons.connect_without_contact_rounded,
                      iconColor: AppColors.success,
                      title: isStudent
                          ? (isHindi ? 'मेरे मार्गदर्शन सत्र' : 'My Mentorship Sessions')
                          : (isHindi
                              ? 'मार्गदर्शन अनुरोध व सत्र'
                              : 'Mentorship Requests & Schedule'),
                      subtitle: isStudent
                          ? (isHindi
                              ? 'निर्धारित मेंटरशिप सत्र एवं मीटिंग लिंक देखें'
                              : 'View accepted/scheduled sessions and meeting links')
                          : (isHindi
                              ? 'छात्र अनुरोध स्वीकार व सत्र निर्धारित करें'
                              : 'Accept, schedule or review mentorship sessions'),
                      badgeCount: isStudent ? _myMentorCount : totalMentorshipCount,
                      badgeColor: AppColors.success,
                      onTap: () => showMentorshipInboxSheet(
                        context,
                        isHindi: isHindi,
                        onUpdated: _loadPortalBadges,
                      ),
                    ),
                    if (isAdmin) ...[
                      const Divider(height: 1),
                      _buildMenuActionTile(
                        icon: Icons.admin_panel_settings_rounded,
                        iconColor: AppColors.royalCrimson,
                        title: isHindi
                            ? 'एग्जीक्यूटिव एडमिन कंट्रोल सेंटर'
                            : 'Executive Admin Control Center',
                        subtitle: isHindi
                            ? 'सभी सदस्य, नौकरियाँ, RSVP पास, मेमोरी व नोटिस प्रबंधन'
                            : 'Manage members, jobs, all event RSVPs, memories & live notice',
                        onTap: () => showAdminControlCenterSheet(
                          context,
                          isHindi: isHindi,
                          initialTab: 0,
                        ),
                      ),
                      const Divider(height: 1),
                      _buildMenuActionTile(
                        icon: Icons.verified_user_outlined,
                        iconColor: AppColors.success,
                        title: isHindi
                            ? 'एडमिन: सदस्य सत्यापन व निर्देशिका'
                            : 'Admin: Verify & Manage Alumni',
                        subtitle: isHindi
                            ? 'तुरंत वेरिफाई, मेंटर टॉगल व नया सदस्य जोड़ें'
                            : 'Verify members, bulk approve, toggle mentors or add profiles',
                        onTap: () => showAdminControlCenterSheet(
                          context,
                          isHindi: isHindi,
                          initialTab: 1,
                        ),
                      ),
                      const Divider(height: 1),
                      _buildMenuActionTile(
                        icon: Icons.confirmation_number_outlined,
                        iconColor: AppColors.accentSaffron,
                        title: isHindi
                            ? 'एडमिन: कॉन्क्लेव व सभी RSVP पास'
                            : 'Admin: Conclaves, RSVPs & Memories',
                        subtitle: isHindi
                            ? 'सभी RSVP ई-पास देखें, नए कार्यक्रम व गैलरी फ़ोटो जोड़ें'
                            : 'View all attendee E-Passes, publish events & upload gallery photos',
                        onTap: () => showAdminControlCenterSheet(
                          context,
                          isHindi: isHindi,
                          initialTab: 4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  isHindi ? 'शैक्षणिक एवं प्राथमिकताएं' : 'Academic & Preferences',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.royalNavyDark,
                    fontFamily: 'serif',
                  ),
                ),
              ),

              // Account Info & Language
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.school, color: AppColors.primaryNavy),
                      title: Text(
                        isHindi ? 'विभाग' : 'Department',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        user.departmentName ?? 'MCA',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.account_balance, color: AppColors.primaryNavy),
                      title: Text(
                        isHindi ? 'परिसर' : 'Campus',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        user.campusName ?? 'Bhopal Main Campus',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      onTap: () => showEditProfileSheet(context, isHindi: isHindi),
                      leading: const Icon(Icons.workspace_premium, color: AppColors.primaryNavy),
                      title: Text(
                        isHindi ? 'मेंटर स्थिति' : 'Mentor Status',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        user.openToMentor
                            ? (isHindi ? 'मार्गदर्शन हेतु उपलब्ध' : 'Available for Mentorship')
                            : (isHindi ? 'मेंटरिंग अभी बंद है' : 'Not open for mentoring'),
                        style: TextStyle(
                          fontSize: 12,
                          color: user.openToMentor ? AppColors.success : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Text(
                        isHindi ? 'बदलें' : 'Edit',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.accentSaffron,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Consumer<LanguageProvider>(
                      builder: (context, langProv, _) => ListTile(
                        leading: const Icon(Icons.language_rounded, color: AppColors.primaryNavy),
                        title: const Text(
                          'Language / भाषा',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          langProv.isHindi ? 'हिंदी (Hindi)' : 'English',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Switch(
                          value: langProv.isHindi,
                          onChanged: (_) => langProv.toggleLanguage(),
                          activeColor: AppColors.accentSaffron,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await context.read<AuthProvider>().logout();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isHindi ? 'सफलतापूर्वक लॉग आउट हो गया।' : 'Logged out successfully.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.logout, size: 18, color: AppColors.error),
                  label: Text(
                    isHindi ? 'लॉग आउट करें (Sign Out)' : 'Sign Out',
                    style: const TextStyle(color: AppColors.error),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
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
