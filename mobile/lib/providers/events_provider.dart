import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/event_model.dart';

class EventsProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();

  // Instant pre-cached events for zero-delay Frame 1 rendering
  static final List<EventModel> _defaultEvents = [
    EventModel(
      id: 1,
      title: 'Abhyuday 2026: 35th National Alumni Conclave',
      hindiTitle: 'अभ्युदय 2026: 35वां राष्ट्रीय पूर्व छात्र महाकुंभ',
      category: 'Annual Flagship',
      eventDate: 'November 28, 2026 • 10:00 AM IST',
      venue: 'Ganesh Shankar Vidyarthi Auditorium, MCU Bhopal',
      campusName: 'Bhopal Main Campus',
      description:
          'Join over 2,500 MCU alumni leaders across India and abroad for a day of panel keynotes, lifetime achievement honours, and networking.',
      bannerUrl: 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&q=80',
      totalSeats: 2500,
      rsvpCount: 840,
      badgeText: 'National Conclave • Open RSVP',
      organizerName: 'MCU Alumni & Academic Council',
    ),
    EventModel(
      id: 2,
      title: 'Media-Tech & Generative AI Masterclass',
      hindiTitle: 'मीडिया-टेक एवं जनरेटिव एआई कार्यशाला',
      category: 'Masterclass',
      eventDate: 'December 12, 2026 • 02:30 PM IST',
      venue: 'Virtual Livestream & MCU Digital Lab',
      campusName: 'Bhopal Main Campus',
      description:
          'Hands-on workshop led by alumni tech directors on leveraging AI tools for investigative journalism, automated video editing, and data integrity.',
      bannerUrl: 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?w=800&q=80',
      totalSeats: 500,
      rsvpCount: 310,
      badgeText: 'Virtual & In-person',
      organizerName: 'Faculty of Computer Applications & IT',
    ),
  ];

  List<EventModel> events = List.from(_defaultEvents);
  final Map<int, Map<String, String>> confirmedPasses = {};
  bool isLoading = false;

  EventsProvider({bool fetchOnInit = true}) {
    if (fetchOnInit) {
      fetchEvents();
    }
  }

  Future<void> fetchEvents({bool forceRediscover = false}) async {
    try {
      if (forceRediscover) {
        await _api.rediscoverGateway();
      }
      final res = await _api.get(ApiEndpoints.eventsList);
      if (res.statusCode == 200 && res.data != null) {
        final List list;
        if (res.data is List) {
          list = res.data;
        } else if (res.data is Map && res.data['events'] is List) {
          list = res.data['events'];
        } else {
          list = [];
        }

        if (list.isNotEmpty) {
          events = list
              .map((e) => EventModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          isLoading = false;
          notifyListeners();
          return;
        }
      }
    } catch (_) {}

    if (events.isEmpty) {
      events = List.from(_defaultEvents);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> rsvpEvent({
    required EventModel event,
    required String attendeeName,
    required String attendeeEmail,
    String? attendeePhone,
    int? batchYear,
    String? campus,
    int guestCount = 1,
  }) async {
    try {
      final res = await _api.post(
        ApiEndpoints.eventRsvp(event.id),
        data: {
          'attendee_name': attendeeName.trim(),
          'attendee_email': attendeeEmail.trim(),
          if (attendeePhone != null && attendeePhone.trim().isNotEmpty)
            'attendee_phone': attendeePhone.trim(),
          'batch_year': ?batchYear,
          if (campus != null && campus.trim().isNotEmpty) 'campus': campus.trim(),
          'guest_count': guestCount < 1 ? 1 : guestCount,
        },
      );

      final data = res.data is Map ? res.data : {};
      final newCount = data['rsvp_count'] is int
          ? data['rsvp_count'] as int
          : event.rsvpCount + (guestCount < 1 ? 1 : guestCount);
      final ticket = data['ticket_pass_code']?.toString() ??
          'ABHYUDAY-2026-${event.id}-${DateTime.now().millisecondsSinceEpoch % 100000}';
      final msg = data['message']?.toString() ?? 'RSVP confirmed!';

      confirmedPasses[event.id] = {
        'ticketCode': ticket,
        'name': attendeeName.trim(),
        'email': attendeeEmail.trim(),
        'batch': (batchYear ?? 2024).toString(),
        'campus': (campus ?? 'Bhopal').trim(),
        'guests': (guestCount < 1 ? 1 : guestCount).toString(),
      };

      final idx = events.indexWhere((e) => e.id == event.id);
      if (idx != -1) {
        events[idx] = events[idx].copyWith(rsvpCount: newCount);
      }
      notifyListeners();

      return {
        'success': true,
        'message': ticket.isNotEmpty ? '$msg (Pass: $ticket)' : msg,
        'ticketCode': ticket,
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Could not submit RSVP. Please check backend connection and try again.',
        ),
      };
    }
  }

  Future<Map<String, dynamic>> createEvent({
    required String title,
    String? hindiTitle,
    required String venue,
    required String eventDate,
    String? startTime,
    String category = 'National Conclave',
    String description = '',
    String? bannerUrl,
    int totalSeats = 500,
    String? badgeText,
  }) async {
    try {
      final res = await _api.post(
        ApiEndpoints.eventsList,
        data: {
          'title': title.trim(),
          'hindi_title': (hindiTitle ?? title).trim(),
          'venue': venue.trim(),
          'event_date': eventDate.trim(),
          if (startTime != null && startTime.trim().isNotEmpty) 'start_time': startTime.trim(),
          'category': category.trim(),
          'description': description.trim(),
          if (bannerUrl != null && bannerUrl.trim().isNotEmpty) 'banner_url': bannerUrl.trim(),
          'total_seats': totalSeats,
          if (badgeText != null && badgeText.trim().isNotEmpty) 'badge_text': badgeText.trim(),
        },
      );
      await fetchEvents();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Conclave published!',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(e, 'Failed to create conclave.'),
      };
    }
  }

  Future<Map<String, dynamic>> deleteEvent(int eventId) async {
    try {
      final res = await _api.delete(ApiEndpoints.deleteEvent(eventId));
      events.removeWhere((e) => e.id == eventId);
      notifyListeners();
      await fetchEvents();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Conclave deleted.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(e, 'Failed to delete conclave.'),
      };
    }
  }

  Future<List<Map<String, dynamic>>> adminFetchAllRsvps() async {
    try {
      final res = await _api.get(ApiEndpoints.allEventRsvps);
      if (res.statusCode == 200 && res.data is Map && res.data['registrations'] is List) {
        return (res.data['registrations'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
