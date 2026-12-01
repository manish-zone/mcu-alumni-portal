import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/alumni_model.dart';
import '../../providers/alumni_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/smart_avatar.dart';
import 'alumni_detail_screen.dart';

class AlumniDirectoryScreen extends StatefulWidget {
  const AlumniDirectoryScreen({super.key});

  static const List<String> departments = [
    'All',
    'MCA',
    'BCA',
    'Mentors Only',
  ];

  @override
  State<AlumniDirectoryScreen> createState() => _AlumniDirectoryScreenState();
}

class _AlumniDirectoryScreenState extends State<AlumniDirectoryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<AlumniProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleClearSearch(AlumniProvider alumniProvider) {
    if (_searchController.text.isEmpty) return;
    _searchController.clear();
    alumniProvider.setSearchQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<LanguageProvider>();
    final alumniProvider = context.watch<AlumniProvider>();
    final filteredAlumni = alumniProvider.filteredAlumni;
    final currentDept = alumniProvider.selectedDepartment;
    final isHindi = langProvider.isHindi;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          langProvider.directoryTitle,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: AppColors.royalNavyDark,
            fontFamily: 'serif',
          ),
        ),
      ),
      body: Column(
        children: [
          // 1. Search Box (Water-Glass Style)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                alumniProvider.setSearchQuery(val);
              },
              decoration: InputDecoration(
                hintText: isHindi
                    ? 'नाम, कंपनी, बैच या शहर द्वारा खोजें...'
                    : 'Search alumni by name, role, batch or city...',
                prefixIcon: const Icon(Icons.search, color: AppColors.accentSaffron, size: 20),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  tooltip: isHindi ? 'खोज साफ करें' : 'Clear search',
                  onPressed: () => _handleClearSearch(alumniProvider),
                ),
              ),
            ),
          ),

          // 2. Department & Mentors Horizontal Filter Chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: AlumniDirectoryScreen.departments.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final dept = AlumniDirectoryScreen.departments[index];
                final isSelected = currentDept == dept;
                final isMentorChip = dept == 'Mentors Only';
                final labelText =
                    isMentorChip && isHindi ? 'केवल मेंटर्स' : dept;
                final activeColor = isMentorChip
                    ? AppColors.accentSaffron
                    : AppColors.royalNavyDark;

                return ChoiceChip(
                  avatar: isMentorChip
                      ? Icon(
                          Icons.auto_awesome_rounded,
                          size: 15,
                          color: isSelected
                              ? Colors.white
                              : AppColors.accentSaffron,
                        )
                      : null,
                  label: Text(labelText),
                  selected: isSelected,
                  showCheckmark: !isMentorChip,
                  onSelected: (_) {
                    alumniProvider.setDepartment(dept);
                  },
                  selectedColor: activeColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontSize: 11.5,
                    fontWeight: isSelected || isMentorChip
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected
                          ? activeColor
                          : (isMentorChip
                              ? AppColors.accentSaffron.withValues(alpha: 0.45)
                              : AppColors.glassBorder),
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. Search Results Count & Verification Pill
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    isHindi
                        ? '${filteredAlumni.length} सत्यापित पूर्व छात्र मिले'
                        : 'Showing ${filteredAlumni.length} verified alumni',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.royalNavyDark,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified, size: 12, color: AppColors.successGreen),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Verified MCU Network',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF047857),
                              fontWeight: FontWeight.w800,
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

          // 4. Alumni List
          Expanded(
            child: RefreshIndicator(
              color: AppColors.accentSaffron,
              onRefresh: () => alumniProvider.fetchAlumni(forceRediscover: true),
              child: filteredAlumni.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 320,
                          child: _buildEmptyState(isHindi),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: filteredAlumni.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final alum = filteredAlumni[index];
                        return _buildAlumniCard(context, alum, isHindi);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isHindi) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search_outlined, size: 64, color: AppColors.textMuted.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            isHindi ? 'कोई पूर्व छात्र नहीं मिले' : 'No matching alumni found',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.royalNavyDark),
          ),
          const SizedBox(height: 4),
          Text(
            isHindi ? 'कृपया दूसरा कीवर्ड या MCA/BCA फ़िल्टर चुनकर देखें।' : 'Try adjusting your search keywords or MCA/BCA filter.',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildAlumniCard(BuildContext context, AlumniModel alum, bool isHindi) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => AlumniDetailScreen(alumnus: alum)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: AppColors.skyAccent.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FramedMemberAvatar(
                  imageUrl: alum.avatarUrl,
                  name: alum.name,
                  subtitle: '${alum.currentRole} • ${alum.company}',
                  size: 68,
                  isStudent: alum.isStudent,
                  showStarBadge: !alum.isStudent,
                  isHindi: isHindi,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              isHindi && alum.hindiName != null ? alum.hindiName! : alum.name,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: AppColors.royalNavyDark,
                                fontFamily: 'serif',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, size: 16, color: AppColors.successGreen),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${alum.currentRole} • ${alum.company}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentSaffron,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 2),
                              Flexible(
                                child: Text(
                                  alum.location,
                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '•  Batch of ${alum.batchYear}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.royalNavyDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (alum.skills.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: alum.skills.take(3).map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.bgPearlLight,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                    ),
                  );
                }).toList(),
              ),
            ],
            if (alum.openToMentor) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school, size: 13, color: Color(0xFF047857)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isHindi ? 'विद्यार्थी मार्गदर्शन हेतु उपलब्ध' : 'Open to Mentor Students & Juniors',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
