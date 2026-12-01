import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/rsvp_helper.dart';
import '../../providers/language_provider.dart';
import '../../providers/alumni_provider.dart';
import '../../providers/jobs_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/memories_provider.dart';
import '../../widgets/mcu_app_bar.dart';
import '../../widgets/mcu_animated_crest.dart';
import '../../widgets/mcu_live_marquee.dart';
import '../../widgets/smart_avatar.dart';
import '../../widgets/stat_counter_card.dart';
import '../directory/alumni_directory_screen.dart';
import '../directory/alumni_detail_screen.dart';
import '../jobs/jobs_screen.dart';
import '../events/events_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<LanguageProvider>();
    final alumniProvider = context.watch<AlumniProvider>();
    final eventsProvider = context.watch<EventsProvider>();
    final isHindi = langProvider.isHindi;

    return Scaffold(
      appBar: const MCUAppBar(),
      body: RefreshIndicator(
        color: AppColors.accentSaffron,
        backgroundColor: Colors.white,
        onRefresh: () async {
          await langProvider.fetchBroadcastNotice();
          await alumniProvider.fetchAlumni(forceRediscover: true);
          if (!context.mounted) return;
          await context.read<JobsProvider>().fetchJobs();
          if (!context.mounted) return;
          await context.read<EventsProvider>().fetchEvents();
          if (!context.mounted) return;
          await context.read<MemoriesProvider>().fetchMemories();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Dual Marquee Tickers (Notice & Live Network Ticker)
              if (langProvider.noticeEnabled)
                MCULiveMarquee(
                  text: isHindi ? langProvider.noticeTextHi : langProvider.noticeTextEn,
                  badgeText: langProvider.noticeBadge,
                  isNotice: true,
                ),
              MCULiveMarquee(
                text: langProvider.liveTicker,
                badgeText: langProvider.achievementEnabled
                    ? langProvider.achievementBadge
                    : (isHindi ? 'लाइव नेटवर्क' : 'LIVE NETWORK'),
                isNotice: false,
              ),

              // 2. Main Executive Pearl-Sky Hero Section
              _buildHeroSection(context, langProvider, isHindi),

              // 3. Four 3D Sculpted Stat Counter Cards
              _buildStatsGrid(langProvider, isHindi),

              // 4. Quick Action Feature Hub
              _buildQuickActionGrid(context, isHindi),

              // 5. Alumni In The Spotlight
              _buildAlumniSpotlight(context, alumniProvider, isHindi),

              // 6. Students In The Spotlight
              _buildStudentSpotlight(context, alumniProvider, isHindi),

              // 7. Featured Conclave Spotlight Card (First image content)
              _buildFeaturedConclave(context, eventsProvider, isHindi),

              // 8. University Emblem & Footer
              _buildUniversityFooter(langProvider, isHindi),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(
    BuildContext context,
    LanguageProvider langProvider,
    bool isHindi,
  ) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.pearlBgGradient,
        border: Border(
          bottom: BorderSide(color: AppColors.glassBorder, width: 1),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Tech Grid Lines
          Positioned.fill(
            child: Opacity(
              opacity: 0.04,
              child: Image.asset(
                'assets/images/mcu-logo.png',
                cacheWidth: 512,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // 3D Animated Sacred Orbital MCU Crest
                const MCUAnimatedCrest(size: 104),

                const SizedBox(height: 16),

                // Royal Heritage Seal Pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.royalNavyDark,
                        AppColors.primaryNavy,
                        AppColors.royalCrimson,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.6)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.royalNavyDark.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars, color: AppColors.goldAccent, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        langProvider.heroBadge,
                        style: const TextStyle(
                          color: AppColors.goldLightBg,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Main Editorial Headline
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.royalNavyDark,
                      fontFamily: 'serif',
                      height: 1.25,
                      letterSpacing: -0.4,
                    ),
                    children: [
                      TextSpan(text: '${langProvider.heroPrefix} '),
                      TextSpan(
                        text: langProvider.heroHighlight,
                        style: const TextStyle(
                          color: AppColors.accentSaffron,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // University Description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    langProvider.heroDescription,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary.withValues(alpha: 0.95),
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // 3D Sculpted Action CTAs Hierarchy (Matching Website Mobile Design)
                // 1. Primary Hero Action: Explore Alumni Directory (Full Width, Perfectly Centered)
                Container(
                  width: double.infinity,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF6A00), Color(0xFFFC4A00), Color(0xFFB91C1C)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentSaffron.withValues(alpha: 0.38),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AlumniDirectoryScreen()),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(Icons.people_alt_rounded, color: Colors.white, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              isHindi ? 'पूर्व छात्र निर्देशिका देखें' : 'Explore Alumni Directory',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // 2. Dual Secondary Actions: Browse Jobs & Find a Mentor (Side-by-side, Equal Height, Perfectly Centered)
                Row(
                  children: [
                    // Browse Jobs (Water-Glass White Style)
                    Expanded(
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.glassBorder, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.skyAccent.withValues(alpha: 0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const JobsScreen()),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Icon(Icons.work_outline_rounded, size: 16, color: AppColors.royalNavyDark),
                                const SizedBox(width: 6),
                                Text(
                                  isHindi ? 'रोजगार अवसर' : 'Browse Jobs',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.royalNavyDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Find a Mentor (Royal Crimson Style)
                    Expanded(
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8D0303), Color(0xFF680A13)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFDE68A).withValues(alpha: 0.35), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF680A13).withValues(alpha: 0.22),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const AlumniDirectoryScreen()),
                              );
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const Icon(Icons.explore_rounded, size: 16, color: AppColors.goldAccent),
                                const SizedBox(width: 6),
                                Text(
                                  isHindi ? 'मेंटर खोजें' : 'Find a Mentor',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(LanguageProvider langProvider, bool isHindi) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
        children: [
          StatCounterCard(
            value: langProvider.alumniCount,
            label: 'GLOBAL ALUMNI',
            hindiLabel: 'वैश्विक पूर्व छात्र',
            isHindi: isHindi,
            icon: Icons.groups,
            iconColor: AppColors.accentSaffron,
          ),
          StatCounterCard(
            value: '650+',
            label: 'MEDIA PARTNERS',
            hindiLabel: 'मीडिया संस्थान',
            isHindi: isHindi,
            icon: Icons.business,
            iconColor: AppColors.royalCrimson,
          ),
          StatCounterCard(
            value: '34+',
            label: 'GLORIOUS BATCHES',
            hindiLabel: 'गौरवशाली बैच',
            isHindi: isHindi,
            icon: Icons.school,
            iconColor: AppColors.goldDark,
          ),
          StatCounterCard(
            value: '28+',
            label: 'COUNTRIES',
            hindiLabel: 'देशों में सक्रिय',
            isHindi: isHindi,
            icon: Icons.public,
            iconColor: AppColors.primaryNavy,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionGrid(BuildContext context, bool isHindi) {
    final actions = [
      {
        'title': isHindi ? 'निर्देशिका' : 'Directory',
        'sub': isHindi ? 'पूर्व छात्र खोजें' : 'Global Search',
        'icon': Icons.people,
        'color': AppColors.skyAccent,
        'route': 'directory',
      },
      {
        'title': isHindi ? 'रोजगार हब' : 'Jobs Hub',
        'sub': isHindi ? 'रेफरल अवसर' : 'Referral Portal',
        'icon': Icons.work,
        'color': AppColors.accentSaffron,
        'route': 'jobs',
      },
      {
        'title': isHindi ? 'महाकुंभ 2026' : 'Abhyuday 2026',
        'sub': isHindi ? 'राष्ट्रीय सम्मेलन' : 'Conclaves & RSVP',
        'icon': Icons.event,
        'color': AppColors.successGreen,
        'route': 'events',
      },
      {
        'title': isHindi ? 'मार्गदर्शन' : 'Mentorship',
        'sub': isHindi ? '1-on-1 मेंटर' : 'Industry Guides',
        'icon': Icons.school,
        'color': const Color(0xFF8B5CF6),
        'route': 'directory',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: actions.map((item) {
          final color = item['color'] as Color;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                final route = item['route'] as String;
                if (route == 'directory') {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AlumniDirectoryScreen()),
                  );
                } else if (route == 'jobs') {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const JobsScreen()),
                  );
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EventsScreen()),
                  );
                }
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.6)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.skyAccent.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(item['icon'] as IconData, color: color, size: 18),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['title'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.royalNavyDark,
                      ),
                    ),
                    Text(
                      item['sub'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFeaturedConclave(
    BuildContext context,
    EventsProvider eventsProvider,
    bool isHindi,
  ) {
    if (eventsProvider.events.isEmpty) return const SizedBox.shrink();
    final ev = eventsProvider.events.first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isHindi ? 'वार्षिक महाकुंभ एवं संगोष्ठी' : 'Featured National Conclave',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.royalNavyDark,
                  fontFamily: 'serif',
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EventsScreen()),
                  );
                },
                child: Text(
                  isHindi ? 'सभी देखें →' : 'View All →',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentSaffron,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.glassBorder),
              boxShadow: [
                BoxShadow(
                  color: AppColors.skyAccent.withValues(alpha: 0.1),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Saffron Accent Bar
                  Container(height: 3, color: AppColors.accentSaffron),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                gradient: AppColors.saffronBadgeGradient,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                ev.category.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.location_on, size: 14, color: AppColors.crimsonRed),
                            const SizedBox(width: 3),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 150),
                              child: Text(
                                ev.venue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isHindi && ev.hindiTitle != null ? ev.hindiTitle! : ev.title,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.royalNavyDark,
                            fontFamily: 'serif',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ev.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            // Date & Time (Flexible)
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.primaryNavy),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      ev.eventDate,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            // RSVP Counter Badge (Water-Glass Chip)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.skyAccent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.skyAccent.withValues(alpha: 0.35),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.people_alt_rounded,
                                    size: 12,
                                    color: AppColors.skyAccent,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${ev.rsvpCount} ${isHindi ? 'पंजीकृत' : 'Attending'}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.skyAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Builder(
                          builder: (_) {
                            final pass = eventsProvider.confirmedPasses[ev.id];
                            return SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    handleEventRsvp(context, ev, isHindi: isHindi),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: pass != null
                                      ? AppColors.success
                                      : AppColors.accentSaffron,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: Icon(
                                  pass != null
                                      ? Icons.verified_rounded
                                      : Icons.confirmation_number_outlined,
                                  size: 16,
                                ),
                                label: Text(
                                  pass != null
                                      ? (isHindi
                                          ? '✓ RSVP दर्ज • ई-पास देखें'
                                          : '✓ RSVP Confirmed • View E-Pass')
                                      : (isHindi
                                          ? 'महाकुंभ हेतु RSVP दर्ज करें'
                                          : 'Confirm RSVP Attendance'),
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                                ),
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
          ),
        ],
      ),
    );
  }

  Widget _buildAlumniSpotlight(
    BuildContext context,
    AlumniProvider alumniProvider,
    bool isHindi,
  ) {
    final list = alumniProvider.spotlightAlumni.isNotEmpty
        ? alumniProvider.spotlightAlumni
        : alumniProvider.allAlumni;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isHindi ? 'प्रमुख पूर्व छात्र' : 'Alumni In The Spotlight',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.royalNavyDark,
                  fontFamily: 'serif',
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AlumniDirectoryScreen()),
                  );
                },
                child: Text(
                  isHindi ? 'निर्देशिका खोलें →' : 'Explore All →',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentSaffron,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.length.clamp(0, 6),
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final alum = list[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => AlumniDetailScreen(alumnus: alum)),
                    );
                  },
                  child: Container(
                    width: 154,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.6)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.skyAccent.withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FramedMemberAvatar(
                          imageUrl: alum.avatarUrl,
                          name: alum.name,
                          subtitle: '${alum.currentRole} • ${alum.company}',
                          size: 72,
                          isStudent: alum.isStudent,
                          showStarBadge: !alum.isStudent,
                          isHindi: isHindi,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isHindi && alum.hindiName != null ? alum.hindiName! : alum.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.royalNavyDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          alum.company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentSaffron,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.royalNavyDark.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Batch of ${alum.batchYear}',
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppColors.royalNavyDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentSpotlight(
    BuildContext context,
    AlumniProvider alumniProvider,
    bool isHindi,
  ) {
    final students = alumniProvider.spotlightStudents;
    if (students.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  isHindi ? 'छात्र प्रतिभा एवं नवाचार' : 'Students In The Spotlight',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.royalNavyDark,
                    fontFamily: 'serif',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AlumniDirectoryScreen()),
                  );
                },
                child: Text(
                  isHindi ? 'सभी छात्र →' : 'Explore All →',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentSaffron,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: students.length.clamp(0, 8),
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final stu = students[index];
                final displayName = isHindi && (stu.hindiName?.isNotEmpty ?? false)
                    ? stu.hindiName!
                    : stu.name;
                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => AlumniDetailScreen(alumnus: stu)),
                    );
                  },
                  child: Container(
                    width: 154,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.6)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.skyAccent.withValues(alpha: 0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FramedMemberAvatar(
                          imageUrl: stu.avatarUrl,
                          name: stu.name,
                          subtitle: '${stu.displaySpecialization} • Batch of ${stu.batchYear}',
                          size: 72,
                          isStudent: true,
                          showStarBadge: false,
                          isHindi: isHindi,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.royalNavyDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stu.displaySpecialization,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0284C7),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${stu.degree ?? stu.department} • ${stu.batchYear}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0369A1),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUniversityFooter(LanguageProvider langProvider, bool isHindi) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.royalNavyDark,
      ),
      child: Column(
        children: [
          Image.asset(
            'assets/images/mcu-logo.png',
            height: 48,
            cacheWidth: 180,
            errorBuilder: (_, __, ___) => const Icon(Icons.school, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 8),
          Text(
            langProvider.universityName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w900,
              fontFamily: 'serif',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isHindi
                ? 'एशिया का प्रथम राष्ट्रीय पत्रकारिता एवं संचार विश्वविद्यालय • स्थापना 1990'
                : "Asia's First National Journalism & Communication University • Estd. 1990",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Bishankhedi, Bhopal, Madhya Pradesh 462044',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
