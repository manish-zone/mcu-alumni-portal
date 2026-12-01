import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';

class LanguageProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();
  String _lang = 'en';
  String get lang => _lang;
  bool get isHindi => _lang == 'hi';

  // CMS dynamic portal content (synced with web LanguageContext & Admin Broadcast)
  String alumniCount = '5000+';
  String directoryTitleEn = 'Global Alumni Directory';
  String directoryTitleHi = 'वैश्विक पूर्व छात्र निर्देशिका';
  String directorySubtitleEn = 'Search and connect with over 5000 media and tech professionals worldwide.';
  String directorySubtitleHi = 'विश्वभर में कार्यरत 5000+ पूर्व छात्रों से सीधे जुड़ें और संपर्क सूत्र स्थापित करें।';
  String heroTickerEn = '🟢 Live Network: 5000+ Verified Alumni across Global Media & Tech Enterprises';
  String heroTickerHi = '🟢 लाइव नेटवर्क: 5000+ सत्यापित पूर्व छात्र विश्वभर के मीडिया एवं IT संस्थानों में';

  bool noticeEnabled = true;
  String noticeBadge = 'OFFICIAL NOTICE';
  String noticeTextEn = '📢 Abhyuday 2026: 35th National Alumni Conclave Delegate RSVP Now Open';
  String noticeTextHi = '📢 अभ्युदय 2026: 35वां राष्ट्रीय पूर्व छात्र महाकुंभ पंजीयन प्रारंभ • सभागार, भोपाल';
  bool achievementEnabled = false;
  String achievementBadge = 'ALUMNI ACHIEVEMENT';

  LanguageProvider() {
    _loadLanguagePreference();
    fetchBroadcastNotice();
  }

  Future<void> fetchBroadcastNotice() async {
    try {
      final res = await _api.get(ApiEndpoints.broadcastNotice);
      if (res.statusCode == 200 && res.data is Map) {
        final data = Map<String, dynamic>.from(res.data as Map);
        noticeEnabled = data['enabled'] != false;
        noticeBadge = (data['badge'] ?? 'OFFICIAL NOTICE').toString();
        final en = (data['text_en'] ?? data['textEn'] ?? '').toString().trim();
        final hi = (data['text_hi'] ?? data['textHi'] ?? '').toString().trim();
        if (en.isNotEmpty) noticeTextEn = en;
        if (hi.isNotEmpty) noticeTextHi = hi;
        achievementEnabled = data['achievement_enabled'] == true ||
            data['achievementEnabled'] == true;
        final achBadge =
            (data['achievement_badge'] ?? data['achievementBadge'] ?? '').toString().trim();
        if (achBadge.isNotEmpty) achievementBadge = achBadge;
        final achEn =
            (data['achievement_text_en'] ?? data['achievementTextEn'] ?? '').toString().trim();
        final achHi =
            (data['achievement_text_hi'] ?? data['achievementTextHi'] ?? '').toString().trim();
        if (achEn.isNotEmpty) heroTickerEn = achEn;
        if (achHi.isNotEmpty) heroTickerHi = achHi;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<Map<String, dynamic>> updateBroadcastNotice({
    required bool enabled,
    required String badge,
    required String textEn,
    required String textHi,
    bool achievementEnabledFlag = false,
    String? achTextEn,
    String? achTextHi,
  }) async {
    final payload = {
      'enabled': enabled,
      'badge': badge.trim().isNotEmpty ? badge.trim() : 'OFFICIAL NOTICE',
      'text_en': textEn.trim(),
      'text_hi': textHi.trim(),
      'achievement_enabled': achievementEnabledFlag,
      'achievement_badge': achievementBadge,
      'achievement_text_en': (achTextEn ?? heroTickerEn).trim(),
      'achievement_text_hi': (achTextHi ?? heroTickerHi).trim(),
    };

    try {
      final res = await _api.put(ApiEndpoints.broadcastNotice, data: payload);
      noticeEnabled = enabled;
      noticeBadge = payload['badge'] as String;
      if (textEn.trim().isNotEmpty) noticeTextEn = textEn.trim();
      if (textHi.trim().isNotEmpty) noticeTextHi = textHi.trim();
      achievementEnabled = achievementEnabledFlag;
      if ((achTextEn ?? '').trim().isNotEmpty) heroTickerEn = achTextEn!.trim();
      if ((achTextHi ?? '').trim().isNotEmpty) heroTickerHi = achTextHi!.trim();
      notifyListeners();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Broadcast notice updated live!',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to update portal broadcast notice.',
        ),
      };
    }
  }

  Future<void> _loadLanguagePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lang = prefs.getString('mcu_portal_lang') ?? 'en';
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleLanguage() async {
    _lang = _lang == 'en' ? 'hi' : 'en';
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mcu_portal_lang', _lang);
    } catch (_) {}
  }

  // Helper getters for bilingual UI
  String get universityName => isHindi
      ? 'माखनलाल चतुर्वेदी राष्ट्रीय पत्रकारिता एवं संचार विश्वविद्यालय'
      : 'Makhanlal Chaturvedi National University of Journalism & Communication';

  String get shortUniversityName => isHindi
      ? 'माखनलाल चतुर्वेदी वि.वि. भोपाल'
      : 'MCU University Bhopal';

  String get associationBadge => isHindi
      ? 'पूर्व छात्र महासंघ'
      : 'MCU Alumni Association';

  String get heroBadge => isHindi
      ? '35 वर्षों की गौरवशाली पत्रकारिता यात्रा (1990 - 2026)'
      : '35 Years of Media Excellence (1990 - 2026)';

  String get heroPrefix => isHindi
      ? 'जहाँ भारतीय पत्रकारिता को मिली'
      : 'Where Indian Media Finds Its';

  String get heroHighlight => isHindi
      ? 'आवाज और अस्मिता'
      : 'Voice & Conscience';

  String get heroDescription => isHindi
      ? 'माखनलाल चतुर्वेदी राष्ट्रीय पत्रकारिता एवं संचार विश्वविद्यालय देश-विदेश में कार्यरत 5,000+ टेक उत्साही, डेवलपर्स, इनोवेटर्स एवं IT विशेषज्ञों को जोड़ता है जो तकनीक के भविष्य को दिशा दे रहे हैं।'
      : 'Makhanlal Chaturvedi National University of Journalism and Communication connecting 5,000+ tech enthusiasts, developers, innovators, and IT professionals driving the future of technology.';

  String get directoryTitle => isHindi ? directoryTitleHi : directoryTitleEn;
  String get directorySubtitle => isHindi ? directorySubtitleHi : directorySubtitleEn;
  String get liveTicker => isHindi ? heroTickerHi : heroTickerEn;

  String get findAlumni => isHindi ? 'पूर्व छात्र खोजें' : 'Explore Alumni Directory';
  String get registerAlumni => isHindi ? 'पूर्व छात्र पंजीयन' : 'Register as Alumni';
  String get findMentor => isHindi ? 'मेंटर खोजें' : 'Find a Mentor';
  String get browseJobs => isHindi ? 'रोजगार अवसर' : 'Browse Jobs';
}

