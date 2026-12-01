import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/media_url_helper.dart';
import '../../core/utils/rsvp_helper.dart';
import '../../models/event_model.dart';
import '../../models/memory_model.dart';
import '../../providers/events_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/memories_provider.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final eventsProvider = context.watch<EventsProvider>();
    final memoriesProvider = context.watch<MemoriesProvider>();
    final isHindi = context.watch<LanguageProvider>().isHindi;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isHindi ? 'कॉन्क्लेव एवं परिसर यादें' : 'Conclaves & Campus Memories'),
          bottom: TabBar(
            labelColor: AppColors.primaryNavy,
            indicatorColor: AppColors.accentSaffron,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            tabs: [
              Tab(text: isHindi ? 'आगामी कॉन्क्लेव' : 'Upcoming Conclaves'),
              Tab(text: isHindi ? 'कैंपस यादें' : 'Campus Memories'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Conclaves & Reunions
            RefreshIndicator(
              color: AppColors.accentSaffron,
              onRefresh: () => eventsProvider.fetchEvents(forceRediscover: true),
              child: eventsProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: eventsProvider.events.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final ev = eventsProvider.events[index];
                        final hasBanner = ev.bannerUrl != null && ev.bannerUrl!.trim().isNotEmpty;
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasBanner)
                                (ev.bannerUrl!.trim().startsWith('data:image') &&
                                        buildImageProvider(ev.bannerUrl!) != null)
                                    ? Image(
                                        image: buildImageProvider(ev.bannerUrl!)!,
                                        height: 170,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _EventBannerFallback(event: ev),
                                      )
                                    : CachedNetworkImage(
                                        imageUrl: ev.bannerUrl!,
                                        height: 170,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        placeholder: (_, __) => Container(
                                          height: 170,
                                          color: AppColors.primaryNavy.withOpacity(0.08),
                                          child: const Center(
                                            child: SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                          ),
                                        ),
                                        errorWidget: (_, __, ___) => _EventBannerFallback(event: ev),
                                      )
                              else
                                _EventBannerFallback(event: ev),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppColors.accentSaffron.withOpacity(0.12),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              ev.badgeText ?? 'Official MCU Event',
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.accentSaffron,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${ev.rsvpCount} ${isHindi ? 'सहभागी' : 'Attending'}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.info,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      ev.title,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primaryNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      ev.description,
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_month, size: 14, color: AppColors.primaryNavy),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            ev.eventDate,
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(top: 1),
                                          child: Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            ev.venue,
                                            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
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
                                            onPressed: () => handleEventRsvp(
                                              context,
                                              ev,
                                              isHindi: isHindi,
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: pass != null
                                                  ? AppColors.success
                                                  : AppColors.accentSaffron,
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
                                                      ? 'RSVP उपस्थिति दर्ज करें'
                                                      : 'Confirm RSVP Attendance'),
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
                        );
                      },
                    ),
            ),

            // Tab 2: Campus Memories Photo Archive
            RefreshIndicator(
              color: AppColors.accentSaffron,
              onRefresh: () => memoriesProvider.fetchMemories(forceRediscover: true),
              child: memoriesProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: memoriesProvider.memories.length,
                      itemBuilder: (context, index) {
                        final m = memoriesProvider.memories[index];
                        final displayTitle =
                            isHindi && (m.hindiTitle?.isNotEmpty ?? false) ? m.hindiTitle! : m.title;
                        final fallbackUrl =
                            (m.fallbackImageUrl != null && m.fallbackImageUrl!.trim().isNotEmpty)
                                ? resolveMediaUrl(m.fallbackImageUrl!)
                                : null;

                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _openMemoryViewer(context, m, isHindi),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Hero(
                                          tag: 'memory_photo_${m.id}_$index',
                                          child: _MemoryNetworkImage(
                                            imageUrl: m.imageUrl,
                                            fallbackUrl: fallbackUrl,
                                            fit: BoxFit.cover,
                                            memCacheWidth: 540,
                                          ),
                                        ),
                                        Positioned(
                                          right: 8,
                                          bottom: 8,
                                          child: Container(
                                            padding: const EdgeInsets.all(5),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(0.55),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.fullscreen_rounded,
                                              size: 16,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          displayTitle,
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Year ${m.academicYear} • ${m.category}',
                                          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openMemoryViewer(BuildContext context, MemoryModel memory, bool isHindi) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _MemoryFullScreenViewer(memory: memory, isHindi: isHindi),
      ),
    );
  }
}

class _EventBannerFallback extends StatelessWidget {
  final EventModel event;
  const _EventBannerFallback({required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.royalNavyDark, AppColors.primaryNavy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            top: -12,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentSaffron.withOpacity(0.16),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentSaffron,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.event_available, size: 13, color: Colors.white),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        event.badgeText ?? 'MCU Official Conclave',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontFamily: 'serif',
                  height: 1.25,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MemoryNetworkImage extends StatelessWidget {
  final String imageUrl;
  final String? fallbackUrl;
  final BoxFit fit;
  final int? memCacheWidth;

  const _MemoryNetworkImage({
    required this.imageUrl,
    this.fallbackUrl,
    this.fit = BoxFit.cover,
    this.memCacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: AppColors.primaryNavy.withOpacity(0.08),
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );

    const errorFallback = Center(
      child: Icon(Icons.photo_library_outlined, size: 36, color: AppColors.textMuted),
    );

    if (imageUrl.trim().isEmpty) {
      return errorFallback;
    }

    if (imageUrl.trim().startsWith('data:image')) {
      final baseProvider = buildImageProvider(imageUrl);
      final provider = buildSizedImageProvider(baseProvider, cacheWidth: memCacheWidth);
      if (provider == null) return errorFallback;
      return Image(
        image: provider,
        width: double.infinity,
        fit: fit,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, __, ___) => errorFallback,
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: double.infinity,
      fit: fit,
      memCacheWidth: memCacheWidth,
      maxWidthDiskCache: memCacheWidth != null ? 1080 : null,
      placeholder: (_, __) => placeholder,
      errorWidget: (_, __, ___) {
        if (fallbackUrl != null && fallbackUrl!.isNotEmpty && fallbackUrl != imageUrl) {
          return CachedNetworkImage(
            imageUrl: fallbackUrl!,
            width: double.infinity,
            fit: fit,
            memCacheWidth: memCacheWidth,
            maxWidthDiskCache: memCacheWidth != null ? 1080 : null,
            placeholder: (_, __) => placeholder,
            errorWidget: (_, __, ___) => errorFallback,
          );
        }
        return errorFallback;
      },
    );
  }
}

class _MemoryFullScreenViewer extends StatelessWidget {
  final MemoryModel memory;
  final bool isHindi;

  const _MemoryFullScreenViewer({
    required this.memory,
    required this.isHindi,
  });

  @override
  Widget build(BuildContext context) {
    final displayTitle =
        isHindi && (memory.hindiTitle?.isNotEmpty ?? false) ? memory.hindiTitle! : memory.title;
    final fallbackUrl =
        (memory.fallbackImageUrl != null && memory.fallbackImageUrl!.trim().isNotEmpty)
            ? resolveMediaUrl(memory.fallbackImageUrl!)
            : null;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.5,
                child: Center(
                  child: _MemoryNetworkImage(
                    imageUrl: memory.imageUrl,
                    fallbackUrl: fallbackUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(
                      '${memory.academicYear} • ${memory.category}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Material(
                    color: Colors.black.withOpacity(0.6),
                    shape: const CircleBorder(),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      tooltip: isHindi ? 'बंद करें' : 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.78),
                      Colors.black.withOpacity(0.92),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      displayTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'serif',
                      ),
                    ),
                    if (memory.description != null && memory.description!.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        memory.description!,
                        style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.pinch_outlined, size: 14, color: AppColors.accentSaffron),
                        const SizedBox(width: 6),
                        Text(
                          isHindi ? 'ज़ूम करने के लिए पिंच करें' : 'Pinch to zoom image',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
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
