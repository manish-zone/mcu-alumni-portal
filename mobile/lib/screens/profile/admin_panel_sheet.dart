import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/gallery_image_helper.dart';
import '../../core/utils/media_url_helper.dart';
import '../../models/alumni_model.dart';
import '../../models/event_model.dart';
import '../../models/job_model.dart';
import '../../providers/alumni_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/memories_provider.dart';
import '../../widgets/smart_avatar.dart';

Future<void> showAdminControlCenterSheet(
  BuildContext context, {
  required bool isHindi,
  int initialTab = 0,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _AdminControlCenterModal(
      isHindi: isHindi,
      initialTab: initialTab.clamp(0, 5),
    ),
  );
}

void _showAdminToast(
  BuildContext context, {
  required String message,
  bool isError = false,
}) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: isError ? AppColors.error : AppColors.royalNavyDark,
      content: Text(message),
    ),
  );
}

Widget _adminBadge(String label, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        color: color,
      ),
    ),
  );
}

class _AdminControlCenterModal extends StatefulWidget {
  final bool isHindi;
  final int initialTab;

  const _AdminControlCenterModal({
    required this.isHindi,
    required this.initialTab,
  });

  @override
  State<_AdminControlCenterModal> createState() =>
      _AdminControlCenterModalState();
}

class _AdminControlCenterModalState extends State<_AdminControlCenterModal>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 6,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _jumpToTab(int idx) {
    _tabController.animateTo(idx.clamp(0, 5));
  }

  @override
  Widget build(BuildContext context) {
    final isHindi = widget.isHindi;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.92,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 10, 6),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.royalNavyDark,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.goldAccent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHindi
                              ? 'एग्जीक्यूटिव एडमिन कंट्रोल सेंटर'
                              : 'Executive Admin Control Center',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.royalNavyDark,
                            fontFamily: 'serif',
                          ),
                        ),
                        Text(
                          isHindi
                              ? 'तुरंत लाइव अपडेट • MySQL एवं मोबाइल UI सिंक'
                              : 'Real-time live updates across portal & directory',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.royalNavyDark,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.accentSaffron,
              labelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
              tabs: [
                Tab(text: isHindi ? 'ओवरव्यू व सूचना' : 'Overview & Broadcast'),
                Tab(text: isHindi ? 'पूर्व छात्र व छात्र' : 'Alumni & Students'),
                Tab(text: isHindi ? 'नौकरियाँ व रेफरल' : 'Jobs Board'),
                Tab(text: isHindi ? 'आवेदन व मेंटरशिप' : 'Apps & Mentorship'),
                Tab(text: isHindi ? 'कॉन्क्लेव व RSVP' : 'Conclaves & RSVPs'),
                Tab(text: isHindi ? 'कैंपस यादें' : 'Campus Memories'),
              ],
            ),
            const Divider(height: 1),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _OverviewBroadcastTab(isHindi: isHindi, onNavigateTab: _jumpToTab),
                  _AlumniAdminTab(isHindi: isHindi),
                  _JobsAdminTab(isHindi: isHindi),
                  _InboxAdminTab(isHindi: isHindi),
                  _ConclavesRsvpsAdminTab(isHindi: isHindi),
                  _MemoriesAdminTab(isHindi: isHindi),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewBroadcastTab extends StatefulWidget {
  final bool isHindi;
  final void Function(int) onNavigateTab;

  const _OverviewBroadcastTab({
    required this.isHindi,
    required this.onNavigateTab,
  });

  @override
  State<_OverviewBroadcastTab> createState() => _OverviewBroadcastTabState();
}

class _OverviewBroadcastTabState extends State<_OverviewBroadcastTab> {
  Map<String, dynamic>? _stats;
  bool _loading = true;
  bool _savingBroadcast = false;

  late bool _noticeEnabled;
  late bool _achEnabled;
  late final TextEditingController _badgeCtrl;
  late final TextEditingController _textEnCtrl;
  late final TextEditingController _textHiCtrl;
  late final TextEditingController _achEnCtrl;
  late final TextEditingController _achHiCtrl;

  @override
  void initState() {
    super.initState();
    final lang = context.read<LanguageProvider>();
    _noticeEnabled = lang.noticeEnabled;
    _achEnabled = lang.achievementEnabled;
    _badgeCtrl = TextEditingController(text: lang.noticeBadge);
    _textEnCtrl = TextEditingController(text: lang.noticeTextEn);
    _textHiCtrl = TextEditingController(text: lang.noticeTextHi);
    _achEnCtrl = TextEditingController(text: lang.heroTickerEn);
    _achHiCtrl = TextEditingController(text: lang.heroTickerHi);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final stats = await context.read<AlumniProvider>().fetchPortalStats();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _badgeCtrl.dispose();
    _textEnCtrl.dispose();
    _textHiCtrl.dispose();
    _achEnCtrl.dispose();
    _achHiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alumni = context.watch<AlumniProvider>().allAlumni;
    final jobs = context.watch<JobsProvider>().allJobs;
    final events = context.watch<EventsProvider>().events;
    final memories = context.watch<MemoriesProvider>().memories;
    final pendingCount = alumni.where((a) => !a.isVerified).length;
    final mentorsCount = alumni.where((a) => a.openToMentor).length;
    final totalRsvps = events.fold<int>(0, (sum, e) => sum + e.rsvpCount);

    final kpis = [
      ('Alumni & Students', '${_stats?['total_alumni'] ?? alumni.length}', Icons.people_alt, 1),
      ('Pending Verify', '$pendingCount', Icons.verified_user_outlined, 1),
      ('Active Mentors', '${_stats?['available_mentors'] ?? mentorsCount}', Icons.school_outlined, 1),
      ('Active Jobs', '${_stats?['active_jobs'] ?? jobs.length}', Icons.work_outline, 2),
      ('Events ($totalRsvps RSVPs)', '${events.length}', Icons.event_available, 4),
      ('Campus Memories', '${_stats?['campus_memories'] ?? memories.length}', Icons.photo_library_outlined, 5),
    ];

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kpis.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.05,
            ),
            itemBuilder: (_, idx) {
              final k = kpis[idx];
              return InkWell(
                onTap: () => widget.onNavigateTab(k.$4),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(k.$3, color: AppColors.accentSaffron, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              k.$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppColors.royalNavyDark,
                              ),
                            ),
                            Text(
                              k.$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.campaign_rounded, color: AppColors.accentSaffron, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.isHindi
                            ? 'लाइव पोर्टल सूचना एवं ब्रॉडकास्ट बैनर'
                            : 'Live Broadcast Notice & Home Ticker',
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.royalNavyDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _noticeEnabled,
                  activeColor: AppColors.accentSaffron,
                  title: Text(
                    widget.isHindi ? 'टॉप सूचना बैनर चालू रखें' : 'Show Official Notice Banner on Home',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  onChanged: (v) => setState(() => _noticeEnabled = v),
                ),
                TextField(
                  controller: _badgeCtrl,
                  decoration: InputDecoration(
                    labelText: widget.isHindi ? 'बैज लेबल' : 'Notice Badge Label',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _textEnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notice Ticker Text (English)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _textHiCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notice Ticker Text (Hindi / हिंदी)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _achEnabled,
                  activeColor: AppColors.primaryNavy,
                  title: Text(
                    widget.isHindi ? 'उपलब्धि टिकर हाइलाइट करें' : 'Highlight Alumni Achievement Ticker',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  onChanged: (v) => setState(() => _achEnabled = v),
                ),
                TextField(
                  controller: _achEnCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Live Ticker / Achievement (English)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _achHiCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Live Ticker / Achievement (Hindi)',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _savingBroadcast
                        ? null
                        : () async {
                            setState(() => _savingBroadcast = true);
                            final res = await context
                                .read<LanguageProvider>()
                                .updateBroadcastNotice(
                                  enabled: _noticeEnabled,
                                  badge: _badgeCtrl.text,
                                  textEn: _textEnCtrl.text,
                                  textHi: _textHiCtrl.text,
                                  achievementEnabledFlag: _achEnabled,
                                  achTextEn: _achEnCtrl.text,
                                  achTextHi: _achHiCtrl.text,
                                );
                            if (!mounted) return;
                            setState(() => _savingBroadcast = false);
                            if (!context.mounted) return;
                            _showAdminToast(
                              context,
                              message: res['message']?.toString() ?? 'Updated!',
                              isError: res['success'] != true,
                            );
                          },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentSaffron),
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: Text(
                      _savingBroadcast
                          ? 'Publishing Live...'
                          : (widget.isHindi
                              ? 'सूचना तुरंत लाइव अपडेट करें'
                              : 'Update Broadcast Live Now'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlumniAdminTab extends StatefulWidget {
  final bool isHindi;
  const _AlumniAdminTab({required this.isHindi});

  @override
  State<_AlumniAdminTab> createState() => _AlumniAdminTabState();
}

class _AlumniAdminTabState extends State<_AlumniAdminTab> {
  String _filter = 'all';
  String _search = '';

  Future<void> _openAddMemberDialog() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final roleTitleCtrl = TextEditingController(text: 'Software Engineer');
    final companyCtrl = TextEditingController(text: 'Tech Enterprise');
    final locationCtrl = TextEditingController(text: 'Bhopal, MP');
    final batchCtrl = TextEditingController(text: '2024');
    var roleType = 'alumni';
    var degree = 'Master of Computer Applications (MCA)';
    var openToMentor = true;

    await showDialog<void>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (_, setDlgState) => AlertDialog(
          title: Text(widget.isHindi ? 'नया सदस्य जोड़ें' : 'Add Alumni / Student'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email Address *'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: roleType,
                  decoration: const InputDecoration(labelText: 'Member Role'),
                  items: const [
                    DropdownMenuItem(value: 'alumni', child: Text('Alumni (Graduate)', maxLines: 1, overflow: TextOverflow.ellipsis)),
                    DropdownMenuItem(value: 'student', child: Text('Current Student', maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlgState(() => roleType = v);
                  },
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: degree,
                  decoration: const InputDecoration(labelText: 'Program / Degree'),
                  items: const [
                    DropdownMenuItem(
                      value: 'Master of Computer Applications (MCA)',
                      child: Text('MCA (Computer Applications)', maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'Bachelor of Computer Applications (BCA)',
                      child: Text('BCA (Computer Applications)', maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlgState(() => degree = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: batchCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Batch Year'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: roleTitleCtrl,
                  decoration: const InputDecoration(labelText: 'Current Role'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: companyCtrl,
                  decoration: const InputDecoration(labelText: 'Company / Campus'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: openToMentor,
                  activeColor: AppColors.accentSaffron,
                  title: const Text('Open to Mentor', style: TextStyle(fontSize: 13)),
                  onChanged: (v) => setDlgState(() => openToMentor = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dCtx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || !emailCtrl.text.contains('@')) {
                  _showAdminToast(
                    context,
                    message: 'Please enter valid name and email.',
                    isError: true,
                  );
                  return;
                }
                Navigator.of(dCtx).pop();
                final res = await context.read<AlumniProvider>().adminCreateMember({
                  'name': nameCtrl.text.trim(),
                  'email': emailCtrl.text.trim(),
                  'role': roleType,
                  'degree': degree,
                  'batch_year': int.tryParse(batchCtrl.text.trim()) ?? 2024,
                  'current_role': roleTitleCtrl.text.trim(),
                  'company': companyCtrl.text.trim(),
                  'location': locationCtrl.text.trim(),
                  'open_to_mentor': openToMentor,
                  'is_verified': true,
                });
                if (!mounted) return;
                _showAdminToast(
                  context,
                  message: res['message']?.toString() ?? 'Updated!',
                  isError: res['success'] != true,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentSaffron),
              child: const Text('Save Member'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AlumniProvider>();
    final query = _search.trim().toLowerCase();
    final filtered = prov.allAlumni.where((a) {
      if (_filter == 'pending' && a.isVerified) return false;
      if (_filter == 'verified' && !a.isVerified) return false;
      if (_filter == 'mentors' && !a.openToMentor) return false;
      if (query.isEmpty) return true;
      return a.name.toLowerCase().contains(query) ||
          a.email.toLowerCase().contains(query) ||
          a.company.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search members by name, email, company...',
              prefixIcon: Icon(Icons.search, size: 18),
              isDense: true,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in const [
                        ('all', 'All'),
                        ('verified', 'Verified'),
                        ('pending', 'Pending'),
                        ('mentors', 'Mentors'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(item.$2, style: const TextStyle(fontSize: 11.5)),
                            selected: _filter == item.$1,
                            onSelected: (_) => setState(() => _filter = item.$1),
                            selectedColor: AppColors.royalNavyDark,
                            labelStyle: TextStyle(
                              color: _filter == item.$1 ? Colors.white : AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                onPressed: _openAddMemberDialog,
                style: IconButton.styleFrom(backgroundColor: AppColors.accentSaffron),
                tooltip: 'Add Member',
                icon: const Icon(Icons.person_add_alt_1, size: 18, color: Colors.white),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${filtered.length} members',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
              ),
              TextButton.icon(
                onPressed: () async {
                  final res = await context.read<AlumniProvider>().adminBulkVerifyAll();
                  if (!context.mounted) return;
                  _showAdminToast(
                    context,
                    message: res['message']?.toString() ?? 'Verified all!',
                    isError: res['success'] != true,
                  );
                },
                icon: const Icon(Icons.done_all, size: 16, color: AppColors.success),
                label: const Text(
                  'Verify All Pending',
                  style: TextStyle(fontSize: 11.5, color: AppColors.success, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => prov.fetchAlumni(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final AlumniModel a = filtered[idx];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SmartAvatar(
                            imageUrl: a.avatarUrl,
                            name: a.name,
                            radius: 20,
                            backgroundColor: AppColors.primaryNavy.withValues(alpha: 0.1),
                            textColor: AppColors.royalNavyDark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.royalNavyDark,
                                  ),
                                ),
                                Text(
                                  '${a.currentRole} • ${a.company}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          _adminBadge(
                            a.isStudent ? 'STUDENT' : (a.isVerified ? 'VERIFIED' : 'PENDING'),
                            a.isStudent
                                ? AppColors.info
                                : (a.isVerified ? AppColors.success : AppColors.accentSaffron),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              final res = await context
                                  .read<AlumniProvider>()
                                  .adminVerifyAlumni(a.id, isVerified: !a.isVerified);
                              if (!context.mounted) return;
                              _showAdminToast(
                                context,
                                message: res['message']?.toString() ?? 'Updated',
                                isError: res['success'] != true,
                              );
                            },
                            icon: Icon(
                              a.isVerified ? Icons.pause_circle_outline : Icons.verified_outlined,
                              size: 14,
                            ),
                            label: Text(
                              a.isVerified ? 'Mark Pending' : 'Verify',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final res = await context
                                  .read<AlumniProvider>()
                                  .adminToggleMentor(a.id, openToMentor: !a.openToMentor);
                              if (!context.mounted) return;
                              _showAdminToast(
                                context,
                                message: res['message']?.toString() ?? 'Updated',
                                isError: res['success'] != true,
                              );
                            },
                            icon: Icon(
                              a.openToMentor ? Icons.school : Icons.school_outlined,
                              size: 14,
                              color: a.openToMentor ? AppColors.success : AppColors.textSecondary,
                            ),
                            label: Text(
                              a.openToMentor ? 'Mentor: ON' : 'Mentor: OFF',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                          if ((a.accountRole ?? '').toLowerCase() != 'admin')
                            OutlinedButton.icon(
                              onPressed: () async {
                                final res = await context
                                    .read<AlumniProvider>()
                                    .adminDeleteMember(a.id);
                                if (!context.mounted) return;
                                _showAdminToast(
                                  context,
                                  message: res['message']?.toString() ?? 'Removed',
                                  isError: res['success'] != true,
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side: const BorderSide(color: AppColors.error),
                              ),
                              icon: const Icon(Icons.delete_outline, size: 14),
                              label: const Text('Remove', style: TextStyle(fontSize: 11)),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _JobsAdminTab extends StatefulWidget {
  final bool isHindi;
  const _JobsAdminTab({required this.isHindi});

  @override
  State<_JobsAdminTab> createState() => _JobsAdminTabState();
}

class _JobsAdminTabState extends State<_JobsAdminTab> {
  bool _loading = true;
  List<JobModel> _allJobs = [];
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await context.read<JobsProvider>().adminFetchAllJobs();
    if (!mounted) return;
    setState(() {
      _allJobs = list;
      _loading = false;
    });
  }

  Future<void> _openAdminCreateJob() async {
    final titleCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final locationCtrl = TextEditingController(text: 'Bhopal / Remote');
    final salaryCtrl = TextEditingController(text: '₹8 - ₹15 LPA');
    final descCtrl = TextEditingController();
    var jobType = 'Full-time';

    await showDialog<void>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (_, setDlg) => AlertDialog(
          title: Text(widget.isHindi ? 'नया आधिकारिक अवसर जोड़ें' : 'Post Official Job'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Job Title *')),
                const SizedBox(height: 8),
                TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company *')),
                const SizedBox(height: 8),
                TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: jobType,
                  decoration: const InputDecoration(labelText: 'Job Type'),
                  items: const ['Full-time', 'Internship', 'Part-time', 'Contract / Freelance']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => jobType = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(controller: salaryCtrl, decoration: const InputDecoration(labelText: 'Salary / Stipend')),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description *')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dCtx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty ||
                    companyCtrl.text.trim().isEmpty ||
                    descCtrl.text.trim().isEmpty) {
                  _showAdminToast(context, message: 'Fill required fields.', isError: true);
                  return;
                }
                Navigator.of(dCtx).pop();
                final res = await context.read<JobsProvider>().createJob(
                  title: titleCtrl.text,
                  companyName: companyCtrl.text,
                  location: locationCtrl.text,
                  jobType: jobType,
                  salaryRange: salaryCtrl.text,
                  description: descCtrl.text,
                  referralAlumnusName: 'MCU Placement & Alumni Cell (Official)',
                  referralRole: 'Portal Administrator',
                );
                await _load();
                if (!mounted) return;
                _showAdminToast(
                  context,
                  message: res['message']?.toString() ?? 'Posted!',
                  isError: res['success'] != true,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentSaffron),
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = _allJobs.where((j) {
      if (_statusFilter == 'all') return true;
      return j.status.toLowerCase() == _statusFilter;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in const [
                        ('all', 'All'),
                        ('active', 'Active'),
                        ('pending', 'Pending'),
                        ('rejected', 'Rejected'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(item.$2, style: const TextStyle(fontSize: 11.5)),
                            selected: _statusFilter == item.$1,
                            onSelected: (_) => setState(() => _statusFilter = item.$1),
                            selectedColor: AppColors.royalNavyDark,
                            labelStyle: TextStyle(
                              color: _statusFilter == item.$1 ? Colors.white : AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              IconButton.filled(
                onPressed: _openAdminCreateJob,
                style: IconButton.styleFrom(backgroundColor: AppColors.accentSaffron),
                tooltip: 'Post Job',
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    itemCount: visible.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final j = visible[idx];
                      final st = j.status.toLowerCase();
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    j.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.royalNavyDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _adminBadge(
                                  st.toUpperCase(),
                                  st == 'active'
                                      ? AppColors.success
                                      : (st == 'rejected' ? AppColors.error : AppColors.accentSaffron),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${j.company} • ${j.location}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                OutlinedButton(
                                  onPressed: () async {
                                    final res = await context
                                        .read<JobsProvider>()
                                        .adminUpdateJobStatus(j.id, 'active');
                                    await _load();
                                    if (!context.mounted) return;
                                    _showAdminToast(context, message: res['message']?.toString() ?? 'Approved');
                                  },
                                  child: const Text('Approve', style: TextStyle(fontSize: 11)),
                                ),
                                OutlinedButton(
                                  onPressed: () async {
                                    final res = await context
                                        .read<JobsProvider>()
                                        .adminUpdateJobStatus(j.id, 'rejected');
                                    await _load();
                                    if (!context.mounted) return;
                                    _showAdminToast(context, message: res['message']?.toString() ?? 'Rejected');
                                  },
                                  child: const Text('Reject', style: TextStyle(fontSize: 11)),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final res = await context.read<JobsProvider>().deleteJob(j.id);
                                    await _load();
                                    if (!context.mounted) return;
                                    _showAdminToast(
                                      context,
                                      message: res['message']?.toString() ?? 'Deleted',
                                      isError: res['success'] != true,
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.error,
                                    side: const BorderSide(color: AppColors.error),
                                  ),
                                  icon: const Icon(Icons.delete_outline, size: 14),
                                  label: const Text('Delete', style: TextStyle(fontSize: 11)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _InboxAdminTab extends StatefulWidget {
  final bool isHindi;
  const _InboxAdminTab({required this.isHindi});

  @override
  State<_InboxAdminTab> createState() => _InboxAdminTabState();
}

class _InboxAdminTabState extends State<_InboxAdminTab> {
  bool _loading = true;
  bool _showMentorship = false;
  List<Map<String, dynamic>> _apps = [];
  List<Map<String, dynamic>> _mentorship = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final jobsProv = context.read<JobsProvider>();
    final alumniProv = context.read<AlumniProvider>();
    final apps = await jobsProv.fetchApplications(role: 'admin');
    final ment = await alumniProv.fetchMyMentorshipRequests(role: 'admin');
    if (!mounted) return;
    setState(() {
      _apps = apps;
      _mentorship = ment;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Text('Job Applications (${_apps.length})', overflow: TextOverflow.ellipsis),
                  selected: !_showMentorship,
                  onSelected: (_) => setState(() => _showMentorship = false),
                  selectedColor: AppColors.royalNavyDark,
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: !_showMentorship ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Text('Mentorship (${_mentorship.length})', overflow: TextOverflow.ellipsis),
                  selected: _showMentorship,
                  onSelected: (_) => setState(() => _showMentorship = true),
                  selectedColor: AppColors.royalNavyDark,
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _showMentorship ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: _showMentorship ? _buildMentorshipList() : _buildAppsList(),
                ),
        ),
      ],
    );
  }

  Widget _buildAppsList() {
    if (_apps.isEmpty) {
      return const Center(
        child: Text('No referral applications found.', style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      itemCount: _apps.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final app = _apps[idx];
        final appId = int.tryParse('${app['id']}') ?? 0;
        final status = (app['status'] ?? 'pending').toString();
        final portfolio = (app['portfolio_url'] ?? '').toString().trim();
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      (app['applicant_name'] ?? 'Candidate').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  _adminBadge(status.toUpperCase(), AppColors.info),
                ],
              ),
              Text(
                '${app['job_title'] ?? 'Role'} • ${app['company_name'] ?? ''} (Alumnus: ${app['alumni_name'] ?? 'N/A'})',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              if (portfolio.isNotEmpty) ...[
                const SizedBox(height: 4),
                InkWell(
                  onTap: () {
                    final uri = Uri.tryParse(portfolio);
                    if (uri != null) launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                  child: const Text(
                    'Open Portfolio / Resume →',
                    style: TextStyle(fontSize: 11.5, color: AppColors.info, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      await context.read<JobsProvider>().updateApplicationStatus(applicationId: appId, status: 'referred');
                      await _load();
                    },
                    child: const Text('Refer', style: TextStyle(fontSize: 11)),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await context.read<JobsProvider>().updateApplicationStatus(applicationId: appId, status: 'rejected');
                      await _load();
                    },
                    child: const Text('Reject', style: TextStyle(fontSize: 11)),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await context.read<JobsProvider>().deleteApplication(appId);
                      await _load();
                    },
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                    child: const Text('Delete', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMentorshipList() {
    if (_mentorship.isEmpty) {
      return const Center(
        child: Text('No mentorship requests found.', style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      itemCount: _mentorship.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        final req = _mentorship[idx];
        final reqId = int.tryParse('${req['id']}') ?? 0;
        final status = (req['status'] ?? 'pending').toString();
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${req['mentee_name'] ?? 'Student'} → ${req['mentor_name'] ?? 'Mentor'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  _adminBadge(status.toUpperCase(), AppColors.success),
                ],
              ),
              Text(
                'Topic: ${req['topic'] ?? 'Guidance'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      await context.read<AlumniProvider>().updateMentorshipStatus(requestId: reqId, status: 'accepted');
                      await _load();
                    },
                    child: const Text('Accept', style: TextStyle(fontSize: 11)),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await context.read<AlumniProvider>().deleteMentorshipRequest(reqId);
                      await _load();
                    },
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                    child: const Text('Delete', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ConclavesRsvpsAdminTab extends StatefulWidget {
  final bool isHindi;
  const _ConclavesRsvpsAdminTab({required this.isHindi});

  @override
  State<_ConclavesRsvpsAdminTab> createState() => _ConclavesRsvpsAdminTabState();
}

class _ConclavesRsvpsAdminTabState extends State<_ConclavesRsvpsAdminTab> {
  bool _showRsvps = false;
  bool _loadingRsvps = false;
  List<Map<String, dynamic>> _rsvps = [];

  @override
  void initState() {
    super.initState();
    _loadRsvps();
  }

  Future<void> _loadRsvps() async {
    setState(() => _loadingRsvps = true);
    final list = await context.read<EventsProvider>().adminFetchAllRsvps();
    if (!mounted) return;
    setState(() {
      _rsvps = list;
      _loadingRsvps = false;
    });
  }

  Future<void> _openCreateEventDialog() async {
    final titleCtrl = TextEditingController();
    final hindiTitleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: '2026-12-20');
    final timeCtrl = TextEditingController(text: '10:30 AM IST');
    final venueCtrl = TextEditingController(text: 'Ganesh Shankar Vidyarthi Auditorium, MCU Bhopal');
    final seatsCtrl = TextEditingController(text: '500');
    final descCtrl = TextEditingController();
    String? bannerDataUri;

    await showDialog<void>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (_, setDlg) => AlertDialog(
          title: Text(widget.isHindi ? 'नया कॉन्क्लेव प्रकाशित करें' : 'Create Conclave / Event'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Event Title *')),
                const SizedBox(height: 8),
                TextField(controller: hindiTitleCtrl, decoration: const InputDecoration(labelText: 'Hindi Title')),
                const SizedBox(height: 8),
                TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD) *')),
                const SizedBox(height: 8),
                TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Start Time')),
                const SizedBox(height: 8),
                TextField(controller: venueCtrl, decoration: const InputDecoration(labelText: 'Venue *')),
                const SizedBox(height: 8),
                TextField(controller: seatsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Seats')),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await pickCompressedImageDataUri(source: ImageSource.gallery);
                          if (picked.dataUri != null) {
                            setDlg(() => bannerDataUri = picked.dataUri);
                          }
                        },
                        icon: const Icon(Icons.photo_library_outlined, size: 16),
                        label: Text(
                          bannerDataUri != null ? '✓ Banner Selected' : 'Banner from Gallery',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dCtx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || venueCtrl.text.trim().isEmpty) {
                  _showAdminToast(context, message: 'Title and venue required.', isError: true);
                  return;
                }
                Navigator.of(dCtx).pop();
                final res = await context.read<EventsProvider>().createEvent(
                  title: titleCtrl.text,
                  hindiTitle: hindiTitleCtrl.text,
                  venue: venueCtrl.text,
                  eventDate: dateCtrl.text,
                  startTime: timeCtrl.text,
                  totalSeats: int.tryParse(seatsCtrl.text.trim()) ?? 500,
                  description: descCtrl.text,
                  bannerUrl: bannerDataUri,
                  badgeText: 'Official MCU Event • Open RSVP',
                );
                if (!mounted) return;
                _showAdminToast(
                  context,
                  message: res['message']?.toString() ?? 'Published!',
                  isError: res['success'] != true,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentSaffron),
              child: const Text('Publish Event'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsProv = context.watch<EventsProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Text('Events (${eventsProv.events.length})', overflow: TextOverflow.ellipsis),
                  selected: !_showRsvps,
                  onSelected: (_) => setState(() => _showRsvps = false),
                  selectedColor: AppColors.royalNavyDark,
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: !_showRsvps ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Text('Delegate RSVPs (${_rsvps.length})', overflow: TextOverflow.ellipsis),
                  selected: _showRsvps,
                  onSelected: (_) {
                    setState(() => _showRsvps = true);
                    _loadRsvps();
                  },
                  selectedColor: AppColors.royalNavyDark,
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: _showRsvps ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                onPressed: _openCreateEventDialog,
                style: IconButton.styleFrom(backgroundColor: AppColors.accentSaffron),
                tooltip: 'New Conclave',
                icon: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
        ),
        Expanded(
          child: _showRsvps
              ? (_loadingRsvps
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _loadRsvps,
                      child: _rsvps.isEmpty
                          ? const Center(
                              child: Text('No confirmed delegate RSVPs yet.', style: TextStyle(color: AppColors.textSecondary)),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                              itemCount: _rsvps.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (_, idx) {
                                final r = _rsvps[idx];
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: AppColors.cardBorder),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              (r['attendee_name'] ?? 'Delegate').toString(),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                          _adminBadge((r['ticket_pass_code'] ?? 'PASS').toString(), AppColors.success),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        (r['event_title'] ?? 'MCU Event').toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentSaffron),
                                      ),
                                      Text(
                                        '${r['attendee_email'] ?? ''} • Batch ${r['batch_year'] ?? '-'} • ${r['campus'] ?? 'Bhopal'} • ${r['guest_count'] ?? 1} Guest(s)',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ))
              : RefreshIndicator(
                  onRefresh: () => eventsProv.fetchEvents(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                    itemCount: eventsProv.events.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final EventModel ev = eventsProv.events[idx];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ev.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                                  ),
                                  Text(
                                    '${ev.eventDate} • ${ev.rsvpCount}/${ev.totalSeats} RSVPs',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() => _showRsvps = true);
                                _loadRsvps();
                              },
                              tooltip: 'View RSVPs',
                              icon: const Icon(Icons.confirmation_number_outlined, color: AppColors.primaryNavy),
                            ),
                            IconButton(
                              onPressed: () async {
                                final res = await context.read<EventsProvider>().deleteEvent(ev.id);
                                if (!context.mounted) return;
                                _showAdminToast(
                                  context,
                                  message: res['message']?.toString() ?? 'Deleted',
                                  isError: res['success'] != true,
                                );
                              },
                              tooltip: 'Delete Event',
                              icon: const Icon(Icons.delete_outline, color: AppColors.error),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _MemoriesAdminTab extends StatefulWidget {
  final bool isHindi;
  const _MemoriesAdminTab({required this.isHindi});

  @override
  State<_MemoriesAdminTab> createState() => _MemoriesAdminTabState();
}

class _MemoriesAdminTabState extends State<_MemoriesAdminTab> {
  Future<void> _openUploadMemoryDialog() async {
    final titleCtrl = TextEditingController();
    final hindiCtrl = TextEditingController();
    final yearCtrl = TextEditingController(text: '2026');
    final descCtrl = TextEditingController();
    var category = 'Computer Department';
    String? imageDataUri;

    await showDialog<void>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (_, setDlg) => AlertDialog(
          title: Text(widget.isHindi ? 'कैंपस मेमोरी अपलोड करें' : 'Add Campus Memory'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Memory Title *')),
                const SizedBox(height: 8),
                TextField(controller: hindiCtrl, decoration: const InputDecoration(labelText: 'Hindi Title')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    'Computer Department',
                    'Library',
                    'Computer Labs',
                    'Auditorium',
                    'Culture & Heritage',
                  ]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c, maxLines: 1, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlg(() => category = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Academic Year')),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Caption / Description')),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () async {
                    final picked = await pickCompressedImageDataUri(source: ImageSource.gallery);
                    if (picked.dataUri != null) {
                      setDlg(() => imageDataUri = picked.dataUri);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                  icon: const Icon(Icons.photo_library_outlined, size: 16),
                  label: Text(imageDataUri != null ? '✓ Gallery Image Ready' : 'Pick Photo from Gallery *'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dCtx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || imageDataUri == null) {
                  _showAdminToast(context, message: 'Title and gallery photo required.', isError: true);
                  return;
                }
                Navigator.of(dCtx).pop();
                final res = await context.read<MemoriesProvider>().createMemory(
                  title: titleCtrl.text,
                  hindiTitle: hindiCtrl.text,
                  category: category,
                  academicYear: yearCtrl.text,
                  description: descCtrl.text,
                  imageUrl: imageDataUri!,
                );
                if (!mounted) return;
                _showAdminToast(
                  context,
                  message: res['message']?.toString() ?? 'Memory uploaded!',
                  isError: res['success'] != true,
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentSaffron),
              child: const Text('Upload Memory'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final memProv = context.watch<MemoriesProvider>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${memProv.memories.length} archived campus photos',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              ElevatedButton.icon(
                onPressed: _openUploadMemoryDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentSaffron,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                label: const Text('Upload Photo', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => memProv.fetchMemories(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
              itemCount: memProv.memories.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final m = memProv.memories[idx];
                final imgProv = buildImageProvider(m.imageUrl);
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: imgProv != null
                            ? Image(image: imgProv, width: 56, height: 56, fit: BoxFit.cover)
                            : Container(
                                width: 56,
                                height: 56,
                                color: AppColors.primaryNavy.withValues(alpha: 0.1),
                                child: const Icon(Icons.image),
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Year ${m.academicYear} • ${m.category}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          final res = await context.read<MemoriesProvider>().deleteMemory(m.id);
                          if (!context.mounted) return;
                          _showAdminToast(
                            context,
                            message: res['message']?.toString() ?? 'Deleted',
                            isError: res['success'] != true,
                          );
                        },
                        icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
