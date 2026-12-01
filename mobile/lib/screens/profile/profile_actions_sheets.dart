import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/gallery_image_helper.dart';
import '../../models/job_model.dart';
import '../../providers/alumni_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../widgets/smart_avatar.dart';

void _showActionSnackBar(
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

Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'referred':
    case 'accepted':
    case 'scheduled':
    case 'completed':
      return AppColors.success;
    case 'under_review':
      return AppColors.info;
    case 'rejected':
    case 'declined':
      return AppColors.error;
    default:
      return AppColors.accentSaffron;
  }
}

Widget _buildStatusPill(String rawStatus) {
  final color = _statusColor(rawStatus);
  final label = rawStatus.replaceAll('_', ' ').toUpperCase();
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

Widget _buildSheetHeader(
  BuildContext context, {
  required String title,
  String? subtitle,
}) {
  return Column(
    children: [
      Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryNavy,
                    fontFamily: 'serif',
                  ),
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ],
  );
}

Future<void> showEditProfileSheet(
  BuildContext context, {
  required bool isHindi,
}) async {
  final user = context.read<AuthProvider>().user;
  if (user == null) return;

  final nameCtrl = TextEditingController(text: user.name);
  final hindiNameCtrl = TextEditingController(text: user.hindiName ?? '');
  final roleCtrl = TextEditingController(text: user.currentRole ?? '');
  final companyCtrl = TextEditingController(text: user.company ?? '');
  final locationCtrl = TextEditingController(text: user.location ?? '');
  final batchCtrl = TextEditingController(
    text: (user.batchYear ?? 2020).toString(),
  );
  final degreeCtrl = TextEditingController(text: user.degree ?? '');
  final phoneCtrl = TextEditingController(text: user.phone ?? '');
  final linkedinCtrl = TextEditingController(text: user.linkedinUrl ?? '');
  final existingAvatar = (user.avatarUrl ?? '').trim();
  final existingIsDataUri = existingAvatar.startsWith('data:image');
  final avatarCtrl = TextEditingController(
    text: existingIsDataUri ? '' : existingAvatar,
  );
  final bioCtrl = TextEditingController(text: user.bio ?? '');
  final skillsCtrl = TextEditingController(text: user.skills.join(', '));

  String? pickedDataUri = existingIsDataUri ? existingAvatar : null;
  var openToMentor = user.openToMentor;
  var removeAvatar = false;
  var isSaving = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (modalCtx, setModalState) {
          final previewUrl = removeAvatar
              ? null
              : (pickedDataUri != null && pickedDataUri!.isNotEmpty
                  ? pickedDataUri
                  : avatarCtrl.text.trim());
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.88,
              minChildSize: 0.55,
              maxChildSize: 0.95,
              builder: (_, scrollCtrl) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                    child: _buildSheetHeader(
                      ctx,
                      title: isHindi ? 'प्रोफ़ाइल एवं फ़ोटो संपादन' : 'Edit Profile & Photo',
                      subtitle: user.email,
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(20),
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SmartAvatar(
                              imageUrl: previewUrl,
                              name: nameCtrl.text.trim().isNotEmpty
                                  ? nameCtrl.text.trim()
                                  : user.name,
                              radius: 36,
                              backgroundColor: AppColors.primaryNavy.withValues(alpha: 0.1),
                              textColor: AppColors.royalNavyDark,
                              fontSize: 22,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          final res = await pickCompressedImageDataUri(
                                            source: ImageSource.gallery,
                                          );
                                          if (!modalCtx.mounted) return;
                                          if (res.dataUri != null) {
                                            setModalState(() {
                                              pickedDataUri = res.dataUri;
                                              avatarCtrl.clear();
                                              removeAvatar = false;
                                            });
                                            _showActionSnackBar(
                                              modalCtx,
                                              message: isHindi
                                                  ? 'गैलरी से फ़ोटो लोड हो गई! नीचे "Save" दबाएं।'
                                                  : 'Photo loaded from Gallery! Tap Save below.',
                                            );
                                          } else if (res.error != null) {
                                            _showActionSnackBar(
                                              modalCtx,
                                              message: res.error!,
                                              isError: true,
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primaryNavy,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 8,
                                          ),
                                          minimumSize: Size.zero,
                                        ),
                                        icon: const Icon(Icons.photo_library_outlined, size: 15),
                                        label: Text(
                                          isHindi ? 'गैलरी से चुनें' : 'Gallery Photo',
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () async {
                                          final res = await pickCompressedImageDataUri(
                                            source: ImageSource.camera,
                                          );
                                          if (!modalCtx.mounted) return;
                                          if (res.dataUri != null) {
                                            setModalState(() {
                                              pickedDataUri = res.dataUri;
                                              avatarCtrl.clear();
                                              removeAvatar = false;
                                            });
                                          } else if (res.error != null) {
                                            _showActionSnackBar(
                                              modalCtx,
                                              message: res.error!,
                                              isError: true,
                                            );
                                          }
                                        },
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 8,
                                          ),
                                          minimumSize: Size.zero,
                                        ),
                                        icon: const Icon(Icons.camera_alt_outlined, size: 15),
                                        label: Text(
                                          isHindi ? 'कैमरा' : 'Camera',
                                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if (pickedDataUri != null && !removeAvatar)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Text(
                                        isHindi
                                            ? '✓ कस्टम गैलरी फ़ोटो चयनित'
                                            : '✓ Custom Gallery photo selected',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ),
                                  TextField(
                                    controller: avatarCtrl,
                                    onChanged: (val) => setModalState(() {
                                      removeAvatar = false;
                                      if (val.trim().isNotEmpty) {
                                        pickedDataUri = null;
                                      }
                                    }),
                                    decoration: InputDecoration(
                                      labelText: isHindi ? 'या फ़ोटो URL लिखें' : 'Or Paste Photo URL',
                                      hintText: 'https://...',
                                      isDense: true,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => setModalState(() {
                                      avatarCtrl.clear();
                                      pickedDataUri = null;
                                      removeAvatar = true;
                                    }),
                                    icon: const Icon(Icons.delete_outline, size: 15, color: AppColors.error),
                                    label: Text(
                                      isHindi ? 'फ़ोटो हटाएं' : 'Remove Photo',
                                      style: const TextStyle(color: AppColors.error, fontSize: 11.5),
                                    ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 28),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'पूरा नाम *' : 'Full Name *',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: hindiNameCtrl,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'नाम (हिंदी में)' : 'Name (Hindi / Optional)',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: roleCtrl,
                                decoration: InputDecoration(
                                  labelText: isHindi ? 'वर्तमान पद / भूमिका' : 'Current Role',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: companyCtrl,
                                decoration: InputDecoration(
                                  labelText: isHindi ? 'संस्थान / कंपनी' : 'Company / Org',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: batchCtrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: isHindi ? 'बैच वर्ष' : 'Batch Year',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: degreeCtrl,
                                decoration: InputDecoration(
                                  labelText: isHindi ? 'डिग्री (MCA / BCA)' : 'Degree',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: locationCtrl,
                                decoration: InputDecoration(
                                  labelText: isHindi ? 'शहर / स्थान' : 'Location',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  labelText: isHindi ? 'फ़ोन नंबर' : 'Phone',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: linkedinCtrl,
                          decoration: const InputDecoration(
                            labelText: 'LinkedIn URL',
                            hintText: 'https://www.linkedin.com/in/username',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: skillsCtrl,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'कौशल (कॉमा से अलग करें)' : 'Core Skills (comma-separated)',
                            hintText: 'Flutter, React, Golang, SQL',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: bioCtrl,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'संक्षिप्त परिचय' : 'Bio / Summary',
                          ),
                        ),
                        if (user.role.toLowerCase() != 'student') ...[
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: openToMentor,
                            activeColor: AppColors.accentSaffron,
                            title: Text(
                              isHindi
                                  ? 'छात्रों का मार्गदर्शन करने हेतु उपलब्ध'
                                  : 'Open to Mentor Students & Juniors',
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                            ),
                            onChanged: (v) => setModalState(() => openToMentor = v),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () async {
                                    final fullName = nameCtrl.text.trim();
                                    if (fullName.isEmpty) {
                                      _showActionSnackBar(
                                        context,
                                        message: isHindi ? 'कृपया नाम दर्ज करें।' : 'Please enter your name.',
                                        isError: true,
                                      );
                                      return;
                                    }
                                    setModalState(() => isSaving = true);
                                    final skillsList = skillsCtrl.text
                                        .split(',')
                                        .map((e) => e.trim())
                                        .where((e) => e.isNotEmpty)
                                        .toList();
                                    final parsedBatch = int.tryParse(batchCtrl.text.trim());
                                    final payload = <String, dynamic>{
                                      'name': fullName,
                                      'hindi_name': hindiNameCtrl.text.trim(),
                                      'current_role': roleCtrl.text.trim(),
                                      'company': companyCtrl.text.trim(),
                                      'location': locationCtrl.text.trim(),
                                      if (parsedBatch != null && parsedBatch > 1980) 'batch_year': parsedBatch,
                                      'degree': degreeCtrl.text.trim(),
                                      'phone': phoneCtrl.text.trim(),
                                      'linkedin_url': linkedinCtrl.text.trim(),
                                      'bio': bioCtrl.text.trim(),
                                      'skills': skillsList,
                                      'open_to_mentor': openToMentor,
                                      if (removeAvatar)
                                        'remove_avatar': true
                                      else if (pickedDataUri != null && pickedDataUri!.isNotEmpty)
                                        'avatar_url': pickedDataUri
                                      else if (avatarCtrl.text.trim().isNotEmpty)
                                        'avatar_url': avatarCtrl.text.trim(),
                                    };
                                    final authProv = context.read<AuthProvider>();
                                    final alumniProv = context.read<AlumniProvider>();
                                    final ok = await authProv.updateProfile(payload);
                                    if (ok) {
                                      await alumniProv.fetchAlumni();
                                    }
                                    if (!ctx.mounted) return;
                                    setModalState(() => isSaving = false);
                                    if (ok) {
                                      Navigator.of(ctx).pop();
                                      _showActionSnackBar(
                                        context,
                                        message: isHindi
                                            ? 'प्रोफ़ाइल सफलतापूर्वक अपडेट हो गई!'
                                            : 'Profile updated successfully!',
                                      );
                                    } else {
                                      _showActionSnackBar(
                                        context,
                                        message: authProv.error ?? 'Failed to update profile.',
                                        isError: true,
                                      );
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentSaffron,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: isSaving
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : Text(isHindi ? 'परिवर्तन सहेजें' : 'Save Profile Changes'),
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
      );
    },
  );
}

Future<void> showPostAndManageJobsSheet(
  BuildContext context, {
  required bool isHindi,
  int initialTab = 0,
  VoidCallback? onChanged,
}) async {
  final user = context.read<AuthProvider>().user;
  if (user == null) return;

  final titleCtrl = TextEditingController();
  final companyCtrl = TextEditingController(text: user.company ?? '');
  final locationCtrl = TextEditingController(text: user.location ?? 'Bhopal / Hybrid');
  final expCtrl = TextEditingController(text: '1-3 Years');
  final salaryCtrl = TextEditingController(text: '₹8 - ₹15 LPA');
  final descCtrl = TextEditingController();
  var selectedType = 'Full-time';
  var isSubmitting = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => DefaultTabController(
      length: 2,
      initialIndex: initialTab.clamp(0, 1),
      child: StatefulBuilder(
        builder: (modalCtx, setModalState) {
          final jobsProvider = modalCtx.watch<JobsProvider>();
          final myJobs = jobsProvider.jobsPostedBy(userId: user.id, userName: user.name);

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.85,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
                    child: _buildSheetHeader(
                      ctx,
                      title: isHindi ? 'रोजगार अवसर व प्रबंधन' : 'Alumni Career Opportunities',
                      subtitle: isHindi
                          ? 'अवसर पोस्ट करें या अपने पोस्ट प्रबंधित करें'
                          : 'Post referrals or manage your active listings',
                    ),
                  ),
                  TabBar(
                    labelColor: AppColors.primaryNavy,
                    indicatorColor: AppColors.accentSaffron,
                    tabs: [
                      Tab(text: isHindi ? 'अवसर पोस्ट करें' : 'Post Opportunity'),
                      Tab(text: isHindi ? 'मेरे पोस्ट (${myJobs.length})' : 'My Posted Jobs (${myJobs.length})'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Tab 0: Create Job Form
                        ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            TextField(
                              controller: titleCtrl,
                              decoration: InputDecoration(
                                labelText: isHindi ? 'पद का नाम *' : 'Job Role / Title *',
                                hintText: 'e.g. Software Engineer / Full-Stack Developer',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: companyCtrl,
                              decoration: InputDecoration(
                                labelText: isHindi ? 'कंपनी / संगठन *' : 'Company Name *',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: locationCtrl,
                                    decoration: InputDecoration(
                                      labelText: isHindi ? 'स्थान' : 'Location',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    isExpanded: true,
                                    value: selectedType,
                                    decoration: InputDecoration(
                                      labelText: isHindi ? 'प्रकार' : 'Job Type',
                                    ),
                                    items: const [
                                      'Full-time',
                                      'Internship',
                                      'Part-time',
                                      'Contract / Freelance',
                                    ]
                                        .map(
                                          (t) => DropdownMenuItem(
                                            value: t,
                                            child: Text(
                                              t,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) setModalState(() => selectedType = v);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: expCtrl,
                                    decoration: InputDecoration(
                                      labelText: isHindi ? 'अनुभव' : 'Experience',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: salaryCtrl,
                                    decoration: InputDecoration(
                                      labelText: isHindi ? 'वेतन सीमा' : 'Salary / Stipend',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: descCtrl,
                              maxLines: 4,
                              decoration: InputDecoration(
                                labelText: isHindi ? 'विवरण एवं योग्यता *' : 'Role Description & Skills *',
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: isSubmitting
                                    ? null
                                    : () async {
                                        if (titleCtrl.text.trim().isEmpty ||
                                            companyCtrl.text.trim().isEmpty ||
                                            descCtrl.text.trim().isEmpty) {
                                          _showActionSnackBar(
                                            context,
                                            message: isHindi
                                                ? 'पद, कंपनी और विवरण आवश्यक हैं।'
                                                : 'Title, company, and description are required.',
                                            isError: true,
                                          );
                                          return;
                                        }
                                        setModalState(() => isSubmitting = true);
                                        final res = await context.read<JobsProvider>().createJob(
                                          title: titleCtrl.text,
                                          companyName: companyCtrl.text,
                                          location: locationCtrl.text,
                                          jobType: selectedType,
                                          experienceRequired: expCtrl.text,
                                          salaryRange: salaryCtrl.text,
                                          description: descCtrl.text,
                                          referralAlumnusName:
                                              '${user.name} (Batch of ${user.batchYear ?? 2020})',
                                          referralRole: user.currentRole ?? 'MCU Alumnus',
                                          authorEmail: user.email,
                                          postedByUserId: user.id,
                                        );
                                        if (!ctx.mounted) return;
                                        setModalState(() => isSubmitting = false);
                                        if (res['success'] == true) {
                                          titleCtrl.clear();
                                          descCtrl.clear();
                                          onChanged?.call();
                                          DefaultTabController.of(modalCtx).animateTo(1);
                                          _showActionSnackBar(
                                            context,
                                            message: res['message']?.toString() ?? 'Job posted!',
                                          );
                                        } else {
                                          _showActionSnackBar(
                                            context,
                                            message: res['message']?.toString() ?? 'Failed to post job.',
                                            isError: true,
                                          );
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accentSaffron,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                ),
                                icon: const Icon(Icons.publish_rounded, size: 18),
                                label: Text(
                                  isSubmitting
                                      ? (isHindi ? 'प्रकाशन जारी...' : 'Publishing...')
                                      : (isHindi ? 'अवसर प्रकाशित करें' : 'Publish Opportunity'),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Tab 1: My Posted Jobs
                        myJobs.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Text(
                                    isHindi
                                        ? 'आपने अभी तक कोई रोजगार अवसर पोस्ट नहीं किया है।'
                                        : 'You have not posted any job opportunities yet.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(color: AppColors.textSecondary),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: myJobs.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 12),
                                itemBuilder: (_, i) {
                                  final JobModel job = myJobs[i];
                                  return Container(
                                    padding: const EdgeInsets.all(14),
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
                                                job.title,
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.primaryNavy,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                              tooltip: isHindi ? 'हटाएं' : 'Delete Job',
                                              onPressed: () async {
                                                final res = await modalCtx.read<JobsProvider>().deleteJob(
                                                  job.id,
                                                  requesterEmail: user.email,
                                                );
                                                onChanged?.call();
                                                if (!modalCtx.mounted) return;
                                                _showActionSnackBar(
                                                  modalCtx,
                                                  message: res['message']?.toString() ?? 'Updated.',
                                                  isError: res['success'] != true,
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                        Text(
                                          '${job.company} • ${job.location} (${job.jobType})',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          job.description,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  );
                                },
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
    ),
  );
}

Future<void> showApplicationsSheet(
  BuildContext context, {
  required bool isHindi,
  int initialTab = 0,
  VoidCallback? onUpdated,
}) async {
  final user = context.read<AuthProvider>().user;
  if (user == null) return;
  final isStudent = user.role.toLowerCase() == 'student';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _ApplicationsInboxModal(
      isHindi: isHindi,
      isStudent: isStudent,
      userEmail: user.email,
      initialTab: initialTab,
      onUpdated: onUpdated,
    ),
  );
}

class _ApplicationsInboxModal extends StatefulWidget {
  final bool isHindi;
  final bool isStudent;
  final String userEmail;
  final int initialTab;
  final VoidCallback? onUpdated;

  const _ApplicationsInboxModal({
    required this.isHindi,
    required this.isStudent,
    required this.userEmail,
    required this.initialTab,
    this.onUpdated,
  });

  @override
  State<_ApplicationsInboxModal> createState() => _ApplicationsInboxModalState();
}

class _ApplicationsInboxModalState extends State<_ApplicationsInboxModal> {
  bool _loading = true;
  List<Map<String, dynamic>> _received = [];
  List<Map<String, dynamic>> _applied = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final jobsProv = context.read<JobsProvider>();
    final applied = await jobsProv.fetchApplications(
      role: 'applicant',
      email: widget.userEmail,
    );
    final received = widget.isStudent
        ? <Map<String, dynamic>>[]
        : await jobsProv.fetchApplications(
            role: 'alumni',
            email: widget.userEmail,
          );
    if (!mounted) return;
    setState(() {
      _applied = applied;
      _received = received;
      _loading = false;
    });
  }

  Future<void> _updateStatus(int id, String status) async {
    final res = await context.read<JobsProvider>().updateApplicationStatus(
      applicationId: id,
      status: status,
    );
    await _loadData();
    widget.onUpdated?.call();
    if (!mounted) return;
    _showActionSnackBar(
      context,
      message: res['message']?.toString() ?? 'Updated',
      isError: res['success'] != true,
    );
  }

  Future<void> _withdraw(int id) async {
    final res = await context.read<JobsProvider>().deleteApplication(id);
    await _loadData();
    widget.onUpdated?.call();
    if (!mounted) return;
    _showActionSnackBar(
      context,
      message: res['message']?.toString() ?? 'Withdrawn',
      isError: res['success'] != true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabCount = widget.isStudent ? 1 : 2;
    return DefaultTabController(
      length: tabCount,
      initialIndex: widget.isStudent ? 0 : widget.initialTab.clamp(0, 1),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.82,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
              child: _buildSheetHeader(
                context,
                title: widget.isHindi ? 'रेफरल आवेदन केंद्र' : 'Referral Applications Hub',
                subtitle: widget.userEmail,
              ),
            ),
            if (!widget.isStudent)
              TabBar(
                labelColor: AppColors.primaryNavy,
                indicatorColor: AppColors.accentSaffron,
                tabs: [
                  Tab(
                    text: widget.isHindi
                        ? 'प्राप्त आवेदन (${_received.length})'
                        : 'Received (${_received.length})',
                  ),
                  Tab(
                    text: widget.isHindi
                        ? 'मेरे आवेदन (${_applied.length})'
                        : 'My Applied (${_applied.length})',
                  ),
                ],
              ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : widget.isStudent
                      ? _buildAppliedList()
                      : TabBarView(
                          children: [
                            _buildReceivedList(),
                            _buildAppliedList(),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceivedList() {
    if (_received.isEmpty) {
      return Center(
        child: Text(
          widget.isHindi
              ? 'अभी कोई रेफरल आवेदन प्राप्त नहीं हुआ है।'
              : 'No student referral applications received yet.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _received.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final app = _received[i];
          final appId = int.tryParse('${app['id']}') ?? 0;
          final status = (app['status'] ?? 'pending').toString();
          final portfolio = (app['portfolio_url'] ?? '').toString().trim();
          return Container(
            padding: const EdgeInsets.all(14),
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
                        (app['applicant_name'] ?? 'Applicant').toString(),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                    _buildStatusPill(status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${app['job_title'] ?? 'Role'} • ${app['company_name'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentSaffron,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${app['applicant_email'] ?? ''} ${(app['mcu_batch'] ?? '').toString().isNotEmpty ? "• Batch ${app['mcu_batch']}" : ""}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
                if ((app['cover_note'] ?? '').toString().trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    app['cover_note'].toString(),
                    style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                  ),
                ],
                if (portfolio.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () {
                      final uri = Uri.tryParse(portfolio);
                      if (uri != null) {
                        launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.open_in_new, size: 14, color: AppColors.info),
                        SizedBox(width: 4),
                        Text(
                          'Open Portfolio / Resume Link',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.info,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton(
                      onPressed: () => _updateStatus(appId, 'under_review'),
                      child: const Text('Review', style: TextStyle(fontSize: 11.5)),
                    ),
                    ElevatedButton(
                      onPressed: () => _updateStatus(appId, 'referred'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                      child: const Text('Refer', style: TextStyle(fontSize: 11.5)),
                    ),
                    OutlinedButton(
                      onPressed: () => _updateStatus(appId, 'rejected'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: const Text('Decline', style: TextStyle(fontSize: 11.5)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppliedList() {
    if (_applied.isEmpty) {
      return Center(
        child: Text(
          widget.isHindi
              ? 'आपने अभी तक किसी नौकरी के लिए आवेदन नहीं किया है।'
              : 'You have not submitted any referral applications yet.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _applied.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final app = _applied[i];
          final appId = int.tryParse('${app['id']}') ?? 0;
          final status = (app['status'] ?? 'pending').toString();
          return Container(
            padding: const EdgeInsets.all(14),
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
                        (app['job_title'] ?? 'Opportunity').toString(),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                    _buildStatusPill(status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${app['company_name'] ?? ''} • Referrer: ${app['alumni_name'] ?? 'MCU Alumnus'}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                if (status.toLowerCase() == 'pending') ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => _withdraw(appId),
                      icon: const Icon(Icons.delete_outline, size: 16, color: AppColors.error),
                      label: Text(
                        widget.isHindi ? 'आवेदन वापस लें' : 'Withdraw Application',
                        style: const TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

Future<void> showMentorshipInboxSheet(
  BuildContext context, {
  required bool isHindi,
  VoidCallback? onUpdated,
}) async {
  final user = context.read<AuthProvider>().user;
  if (user == null) return;
  final isStudent = user.role.toLowerCase() == 'student';

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _MentorshipInboxModal(
      isHindi: isHindi,
      isStudent: isStudent,
      userEmail: user.email,
      onUpdated: onUpdated,
    ),
  );
}

class _MentorshipInboxModal extends StatefulWidget {
  final bool isHindi;
  final bool isStudent;
  final String userEmail;
  final VoidCallback? onUpdated;

  const _MentorshipInboxModal({
    required this.isHindi,
    required this.isStudent,
    required this.userEmail,
    this.onUpdated,
  });

  @override
  State<_MentorshipInboxModal> createState() => _MentorshipInboxModalState();
}

class _MentorshipInboxModalState extends State<_MentorshipInboxModal> {
  bool _loading = true;
  List<Map<String, dynamic>> _mentorRequests = [];
  List<Map<String, dynamic>> _menteeSessions = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final prov = context.read<AlumniProvider>();
    final mentee = await prov.fetchMyMentorshipRequests(
      role: 'mentee',
      email: widget.userEmail,
    );
    final mentor = widget.isStudent
        ? <Map<String, dynamic>>[]
        : await prov.fetchMyMentorshipRequests(
            role: 'mentor',
            email: widget.userEmail,
          );
    if (!mounted) return;
    setState(() {
      _menteeSessions = mentee;
      _mentorRequests = mentor;
      _loading = false;
    });
  }

  Future<void> _setStatus(int id, String status, {Map<String, String>? schedule}) async {
    final res = await context.read<AlumniProvider>().updateMentorshipStatus(
      requestId: id,
      status: status,
      sessionDate: schedule?['date'],
      sessionTime: schedule?['time'],
      sessionMode: schedule?['mode'],
      meetingLink: schedule?['link'],
      mentorNote: schedule?['note'],
    );
    await _loadData();
    widget.onUpdated?.call();
    if (!mounted) return;
    _showActionSnackBar(
      context,
      message: res['message']?.toString() ?? 'Updated',
      isError: res['success'] != true,
    );
  }

  Future<void> _openScheduleDialog(int requestId, String menteeName) async {
    final dateCtrl = TextEditingController(text: 'Next Saturday');
    final timeCtrl = TextEditingController(text: '05:00 PM IST');
    final linkCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var mode = 'Google Meet';

    await showDialog<void>(
      context: context,
      builder: (dCtx) => StatefulBuilder(
        builder: (_, setDlgState) => AlertDialog(
          title: Text(widget.isHindi ? 'सत्र निर्धारित करें' : 'Schedule Session ($menteeName)'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: dateCtrl,
                  decoration: InputDecoration(labelText: widget.isHindi ? 'तारीख' : 'Session Date'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: timeCtrl,
                  decoration: InputDecoration(labelText: widget.isHindi ? 'समय' : 'Session Time'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  value: mode,
                  decoration: InputDecoration(labelText: widget.isHindi ? 'माध्यम' : 'Mode'),
                  items: const ['Google Meet', 'Zoom Video Call', 'MCU Campus In-Person']
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            m,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDlgState(() => mode = v);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: linkCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Meeting Link (Optional)',
                    hintText: 'https://meet.google.com/...',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: widget.isHindi ? 'संदेश' : 'Note for Student'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dCtx).pop(),
              child: Text(widget.isHindi ? 'रद्द करें' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dCtx).pop();
                _setStatus(
                  requestId,
                  'scheduled',
                  schedule: {
                    'date': dateCtrl.text.trim(),
                    'time': timeCtrl.text.trim(),
                    'mode': mode,
                    'link': linkCtrl.text.trim(),
                    'note': noteCtrl.text.trim(),
                  },
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentSaffron),
              child: Text(widget.isHindi ? 'निर्धारित करें' : 'Confirm Schedule'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabCount = widget.isStudent ? 1 : 2;
    return DefaultTabController(
      length: tabCount,
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.82,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
              child: _buildSheetHeader(
                context,
                title: widget.isHindi ? 'मेंटरशिप अनुरोध एवं सत्र' : 'Mentorship & Sessions',
                subtitle: widget.userEmail,
              ),
            ),
            if (!widget.isStudent)
              TabBar(
                labelColor: AppColors.primaryNavy,
                indicatorColor: AppColors.accentSaffron,
                tabs: [
                  Tab(
                    text: widget.isHindi
                        ? 'प्राप्त अनुरोध (${_mentorRequests.length})'
                        : 'Incoming (${_mentorRequests.length})',
                  ),
                  Tab(
                    text: widget.isHindi
                        ? 'मेरे सत्र (${_menteeSessions.length})'
                        : 'My Requests (${_menteeSessions.length})',
                  ),
                ],
              ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : widget.isStudent
                      ? _buildMenteeList()
                      : TabBarView(
                          children: [
                            _buildMentorList(),
                            _buildMenteeList(),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMentorList() {
    if (_mentorRequests.isEmpty) {
      return Center(
        child: Text(
          widget.isHindi
              ? 'अभी कोई मेंटरशिप अनुरोध प्राप्त नहीं हुआ है।'
              : 'No incoming mentorship requests yet.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _mentorRequests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final req = _mentorRequests[i];
          final reqId = int.tryParse('${req['id']}') ?? 0;
          final status = (req['status'] ?? 'pending').toString();
          final menteeName = (req['mentee_name'] ?? 'Student').toString();
          return Container(
            padding: const EdgeInsets.all(14),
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
                        menteeName,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                    _buildStatusPill(status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${req['topic'] ?? 'Mentorship Guidance'}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentSaffron,
                  ),
                ),
                if ((req['message'] ?? '').toString().trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    req['message'].toString(),
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
                if ((req['session_date'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Scheduled: ${req['session_date']} • ${req['session_time'] ?? ''} (${req['session_mode'] ?? ''})',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton(
                      onPressed: () => _setStatus(reqId, 'accepted'),
                      child: const Text('Accept', style: TextStyle(fontSize: 11.5)),
                    ),
                    ElevatedButton(
                      onPressed: () => _openScheduleDialog(reqId, menteeName),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                      child: const Text('Schedule', style: TextStyle(fontSize: 11.5)),
                    ),
                    OutlinedButton(
                      onPressed: () => _setStatus(reqId, 'declined'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: const Text('Decline', style: TextStyle(fontSize: 11.5)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenteeList() {
    if (_menteeSessions.isEmpty) {
      return Center(
        child: Text(
          widget.isHindi
              ? 'आपने अभी तक कोई मेंटरशिप सत्र बुक नहीं किया है।'
              : 'You have not requested any mentorship sessions yet.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _menteeSessions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final req = _menteeSessions[i];
          final reqId = int.tryParse('${req['id']}') ?? 0;
          final status = (req['status'] ?? 'pending').toString();
          final meetLink = (req['meeting_link'] ?? '').toString().trim();
          return Container(
            padding: const EdgeInsets.all(14),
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
                        (req['mentor_name'] ?? 'MCU Mentor').toString(),
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                    _buildStatusPill(status),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${req['mentor_role'] ?? ''} • ${req['mentor_company'] ?? ''}',
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Topic: ${req['topic'] ?? 'Mentorship'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentSaffron,
                  ),
                ),
                if ((req['session_date'] ?? '').toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Session: ${req['session_date']} • ${req['session_time'] ?? ''} (${req['session_mode'] ?? ''})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ],
                if (meetLink.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () {
                      final uri = Uri.tryParse(meetLink);
                      if (uri != null) {
                        launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.videocam_outlined, size: 16, color: AppColors.info),
                        SizedBox(width: 4),
                        Text(
                          'Join Scheduled Session',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (status.toLowerCase() == 'pending') ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final res = await context
                            .read<AlumniProvider>()
                            .deleteMentorshipRequest(reqId);
                        await _loadData();
                        widget.onUpdated?.call();
                        if (!mounted) return;
                        _showActionSnackBar(
                          context,
                          message: res['message']?.toString() ?? 'Removed',
                          isError: res['success'] != true,
                        );
                      },
                      icon: const Icon(Icons.close, size: 16, color: AppColors.error),
                      label: Text(
                        widget.isHindi ? 'रद्द करें' : 'Cancel Request',
                        style: const TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
