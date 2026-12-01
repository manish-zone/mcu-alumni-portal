import 'package:intl/intl.dart';
import '../core/utils/media_url_helper.dart';

class EventModel {
  final int id;
  final String title;
  final String? hindiTitle;
  final String category;
  final String eventDate;
  final String? startTime;
  final String venue;
  final String? campusName;
  final String description;
  final String? bannerUrl;
  final String? fallbackBannerUrl;
  final int totalSeats;
  final int rsvpCount;
  final String? badgeText;
  final String organizerName;

  EventModel({
    required this.id,
    required this.title,
    this.hindiTitle,
    required this.category,
    required this.eventDate,
    this.startTime,
    required this.venue,
    this.campusName,
    required this.description,
    this.bannerUrl,
    this.fallbackBannerUrl,
    this.totalSeats = 300,
    this.rsvpCount = 0,
    this.badgeText,
    required this.organizerName,
  });

  EventModel copyWith({
    int? rsvpCount,
  }) {
    return EventModel(
      id: id,
      title: title,
      hindiTitle: hindiTitle,
      category: category,
      eventDate: eventDate,
      startTime: startTime,
      venue: venue,
      campusName: campusName,
      description: description,
      bannerUrl: bannerUrl,
      fallbackBannerUrl: fallbackBannerUrl,
      totalSeats: totalSeats,
      rsvpCount: rsvpCount ?? this.rsvpCount,
      badgeText: badgeText,
      organizerName: organizerName,
    );
  }

  static String _formatEventDate(String rawDate, String? startTime) {
    final trimmed = rawDate.trim();
    if (trimmed.isEmpty) return 'Upcoming';
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      final dateLabel = DateFormat('MMMM d, yyyy').format(parsed.toLocal());
      if (startTime != null && startTime.trim().isNotEmpty) {
        return '$dateLabel • ${startTime.trim()}';
      }
      return dateLabel;
    }
    if (startTime != null &&
        startTime.trim().isNotEmpty &&
        !trimmed.contains(startTime.trim())) {
      return '$trimmed • ${startTime.trim()}';
    }
    return trimmed;
  }

  factory EventModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? 0;
      return 0;
    }

    final rawDate =
        json['event_date']?.toString() ?? json['date']?.toString() ?? 'Upcoming';
    final rawStartTime = json['start_time']?.toString();
    final rawFallbackBanner = json['fallback_banner_url']?.toString();
    final rawBanner =
        json['banner_url']?.toString() ?? json['image']?.toString();

    return EventModel(
      id: parseInt(json['id'] ?? 0),
      title: json['title']?.toString() ?? 'MCU Alumni Conclave',
      hindiTitle: json['hindi_title']?.toString(),
      category: json['category']?.toString() ?? 'Conclave',
      eventDate: _formatEventDate(rawDate, rawStartTime),
      startTime: rawStartTime,
      venue: json['venue']?.toString() ??
          json['location']?.toString() ??
          'MCU Bhopal Campus',
      campusName: json['campus_name']?.toString() ?? 'Bhopal Main Campus',
      description: json['description']?.toString() ?? '',
      bannerUrl: resolveMediaUrl(rawBanner, fallbackUrl: rawFallbackBanner),
      fallbackBannerUrl: rawFallbackBanner,
      totalSeats: parseInt(json['total_seats'] ?? json['seatsTotal'] ?? 300),
      rsvpCount: parseInt(json['rsvp_count'] ?? json['rsvpCount'] ?? 0),
      badgeText: json['badge_text']?.toString() ??
          json['badge']?.toString() ??
          'Official MCU Event',
      organizerName:
          json['organizer_name']?.toString() ?? 'MCU Alumni & Placement Cell',
    );
  }
}
