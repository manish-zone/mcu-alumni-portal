import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/alumni_model.dart';

class AlumniProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();

  // Instant pre-cached roster for zero-delay Frame 1 rendering
  static final List<AlumniModel> _defaultAlumni = [
    AlumniModel(
      id: 1,
      name: 'Prashant Shrivastava',
      hindiName: 'प्रशांत श्रीवास्तव',
      email: 'prashant.s@alumni.mcu.ac.in',
      batchYear: 2011,
      degree: 'Master of Computer Applications (MCA)',
      department: 'MCA',
      campus: 'Bhopal Main Campus',
      currentRole: 'Principal Software Architect',
      company: 'Microsoft India (R&D)',
      location: 'Hyderabad',
      openToMentor: true,
      skills: ['System Architecture', 'Distributed Systems', 'Azure Cloud'],
      avatarUrl: 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=400&q=80',
    ),
    AlumniModel(
      id: 2,
      name: 'Priyanka Sharma',
      hindiName: 'प्रियंका शर्मा',
      email: 'priyanka.s@techmedia.in',
      batchYear: 2015,
      degree: 'Master of Computer Applications (MCA)',
      department: 'MCA',
      campus: 'Bhopal Main Campus',
      currentRole: 'Lead UI/UX Architect',
      company: 'Google India',
      location: 'Bengaluru',
      openToMentor: true,
      skills: ['Flutter & React', 'Design Systems', 'Product Strategy'],
      avatarUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&q=80',
    ),
    AlumniModel(
      id: 3,
      name: 'Vikramaditya Parmar',
      hindiName: 'विक्रमादित्य परमार',
      email: 'vikram.p@alumni.mcu.ac.in',
      batchYear: 2008,
      degree: 'Bachelor of Computer Applications (BCA)',
      department: 'BCA',
      campus: 'Bhopal Main Campus',
      currentRole: 'Principal Cloud Architect',
      company: 'Amazon Web Services (AWS)',
      location: 'Bengaluru',
      openToMentor: true,
      skills: ['Cloud Architecture', 'Golang', 'Kubernetes & Docker'],
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&q=80',
    ),
    AlumniModel(
      id: 4,
      name: 'Ananya Deshmukh',
      hindiName: 'अनन्या देशमुख',
      email: 'ananya.d@alumni.mcu.ac.in',
      batchYear: 2018,
      degree: 'Bachelor of Computer Applications (BCA)',
      department: 'BCA',
      campus: 'Noida Campus',
      currentRole: 'Senior Full-Stack Engineer',
      company: 'Tata Consultancy Services',
      location: 'Mumbai',
      openToMentor: false,
      skills: ['React.js & Next.js', 'TypeScript', 'Node.js & SQL'],
      avatarUrl: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=400&q=80',
    ),
  ];

  static final List<AlumniModel> _fallbackStudents = [
    AlumniModel(
      id: 30,
      name: 'Manish Vishwakarma',
      hindiName: 'मनीष विश्वकर्मा',
      email: 'manish.student@mcu.ac.in',
      batchYear: 2026,
      degree: 'MCA',
      department: 'MCA',
      campus: 'Bhopal Main Campus',
      currentRole: 'Student • Full Stack Software Development',
      company: 'MCU Bhopal (MCA 3rd Semester)',
      location: 'Bhopal, MP',
      openToMentor: false,
      skills: ['Full Stack Web Development', 'React.js & Node.js', 'Python & Software Engineering'],
      accountRole: 'student',
      memberCategory: 'Current Student',
      isStudentFlag: true,
    ),
    AlumniModel(
      id: 22,
      name: 'Sandeep Kumar',
      hindiName: 'संदीप कुमार',
      email: 'sandeep.student@mcu.ac.in',
      batchYear: 2025,
      degree: 'MCA',
      department: 'MCA',
      campus: 'Bhopal Main Campus',
      currentRole: 'Student • Cyber Security',
      company: 'MCU Bhopal (MCA 3rd Semester)',
      location: 'Bhopal, MP',
      openToMentor: false,
      skills: ['Cybersecurity & SOC Operations', 'Network Security', 'Linux'],
      accountRole: 'student',
      memberCategory: 'Current Student',
      isStudentFlag: true,
    ),
  ];

  List<AlumniModel> _allAlumni = List.from(_defaultAlumni);
  bool isLoading = false;
  bool isLiveFromServer = false;
  String searchQuery = '';
  String selectedDepartment = 'All';

  List<AlumniModel> get allAlumni =>
      _allAlumni.where((a) => !a.isAdminAccount).toList();

  List<AlumniModel> get spotlightAlumni =>
      allAlumni.where((a) => !a.isStudent).toList();

  List<AlumniModel> get currentStudents =>
      allAlumni.where((a) => a.isStudent).toList();

  List<AlumniModel> get spotlightStudents =>
      currentStudents.isNotEmpty
          ? currentStudents
          : (!isLiveFromServer ? _fallbackStudents : []);

  bool _matchesProgramFilter(AlumniModel alumnus, String selected) {
    if (selected == 'All') return true;
    if (selected == 'Mentors Only') return alumnus.openToMentor;
    final dept = alumnus.department.toLowerCase();
    final deg = (alumnus.degree ?? '').toLowerCase();
    final combined = '$dept $deg';
    if (selected == 'MCA') {
      return combined.contains('mca') ||
          combined.contains('master of computer');
    }
    if (selected == 'BCA') {
      return combined.contains('bca') ||
          combined.contains('bachelor of computer');
    }
    return alumnus.department == selected;
  }

  List<AlumniModel> get filteredAlumni {
    final query = searchQuery.trim().toLowerCase();
    return allAlumni.where((alumnus) {
      final matchesQuery = query.isEmpty ||
          alumnus.name.toLowerCase().contains(query) ||
          alumnus.company.toLowerCase().contains(query) ||
          alumnus.currentRole.toLowerCase().contains(query) ||
          alumnus.location.toLowerCase().contains(query) ||
          alumnus.department.toLowerCase().contains(query) ||
          (alumnus.degree ?? '').toLowerCase().contains(query) ||
          alumnus.batchYear.toString().contains(query) ||
          alumnus.skills.any((s) => s.toLowerCase().contains(query));

      final matchesDept = _matchesProgramFilter(alumnus, selectedDepartment);

      return matchesQuery && matchesDept;
    }).toList();
  }

  AlumniProvider({bool fetchOnInit = true}) {
    if (fetchOnInit) {
      fetchAlumni();
    }
  }

  void setSearchQuery(String q) {
    searchQuery = q;
    notifyListeners();
  }

  void setAlumniList(List<AlumniModel> items) {
    _allAlumni = items.where((a) => !a.isAdminAccount).toList();
    notifyListeners();
  }

  void setDepartment(String dept) {
    if (dept == 'Mentors Only' && selectedDepartment == 'Mentors Only') {
      selectedDepartment = 'All';
    } else {
      selectedDepartment = dept;
    }
    notifyListeners();
  }

  Future<void> fetchAlumni({bool forceRediscover = false}) async {
    try {
      if (forceRediscover) {
        await _api.rediscoverGateway();
      }
      final res = await _api.get(ApiEndpoints.alumniList);
      if (res.statusCode == 200 && res.data != null) {
        final List list;
        if (res.data is List) {
          list = res.data;
        } else if (res.data is Map && res.data['data'] is List) {
          list = res.data['data'];
        } else if (res.data is Map && res.data['alumni'] is List) {
          list = res.data['alumni'];
        } else {
          list = [];
        }

        if (list.isNotEmpty) {
          _allAlumni = list
              .map((e) => AlumniModel.fromJson(Map<String, dynamic>.from(e)))
              .where((a) => !a.isAdminAccount)
              .toList();
          isLiveFromServer = true;
          isLoading = false;
          notifyListeners();
          return;
        }
      }
    } catch (_) {}

    isLiveFromServer = _api.isConnected;
    if (_allAlumni.isEmpty) {
      _allAlumni = List.from(_defaultAlumni);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> requestMentorship({
    required AlumniModel mentor,
    required String menteeName,
    required String menteeEmail,
    required String topic,
    required String message,
    String menteeStatus = 'Student',
  }) async {
    try {
      final res = await _api.post(
        ApiEndpoints.mentorshipRequest,
        data: {
          'mentor_alumni_id': mentor.id,
          'mentor_email': mentor.email,
          'mentor_name': mentor.name,
          'mentor_role': mentor.currentRole,
          'mentor_company': mentor.company,
          'mentee_name': menteeName.trim(),
          'mentee_email': menteeEmail.trim(),
          'mentee_status': menteeStatus,
          'topic': topic.trim(),
          'message': message.trim(),
        },
      );
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Mentorship request sent to ${mentor.name}!';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to send mentorship request.',
        ),
      };
    }
  }

  Future<List<Map<String, dynamic>>> fetchMyMentorshipRequests({
    required String role,
    String? email,
  }) async {
    try {
      final params = <String, dynamic>{'role': role};
      if (email != null && email.trim().isNotEmpty) {
        if (role == 'mentor') {
          params['mentor_email'] = email.trim();
        } else {
          params['mentee_email'] = email.trim();
        }
      }
      final res = await _api.get(
        ApiEndpoints.mentorshipMyRequests,
        queryParameters: params,
      );
      if (res.statusCode == 200 && res.data is List) {
        return (res.data as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
      if (res.statusCode == 200 && res.data is Map && res.data['requests'] is List) {
        return (res.data['requests'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>> updateMentorshipStatus({
    required int requestId,
    required String status,
    String? sessionDate,
    String? sessionTime,
    String? sessionMode,
    String? meetingLink,
    String? mentorNote,
  }) async {
    try {
      final res = await _api.put(
        ApiEndpoints.mentorshipRequestStatus(requestId),
        data: {
          'status': status,
          'session_date': ?sessionDate,
          'session_time': ?sessionTime,
          'session_mode': ?sessionMode,
          'meeting_link': ?meetingLink,
          'mentor_note': ?mentorNote,
        },
      );
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Mentorship status updated to $status.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to update mentorship request.',
        ),
      };
    }
  }

  Future<Map<String, dynamic>> deleteMentorshipRequest(int requestId) async {
    try {
      final res = await _api.delete(ApiEndpoints.deleteMentorshipRequest(requestId));
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Mentorship request removed.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to remove mentorship request.',
        ),
      };
    }
  }

  Future<Map<String, dynamic>?> fetchPortalStats() async {
    try {
      final res = await _api.get(ApiEndpoints.metaStats);
      if (res.statusCode == 200 && res.data is Map) {
        return Map<String, dynamic>.from(res.data as Map);
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>> adminVerifyAlumni(
    int id, {
    required bool isVerified,
  }) async {
    try {
      final res = await _api.put(
        ApiEndpoints.verifyAlumni(id),
        data: {'is_verified': isVerified},
      );
      await fetchAlumni();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            (isVerified ? 'Member verified!' : 'Verification paused.'),
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to update verification status.',
        ),
      };
    }
  }

  Future<Map<String, dynamic>> adminBulkVerifyAll() async {
    try {
      final res = await _api.post(ApiEndpoints.bulkVerifyAlumni, data: {});
      await fetchAlumni();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'All active portal members verified!',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(e, 'Bulk verification failed.'),
      };
    }
  }

  Future<Map<String, dynamic>> adminToggleMentor(
    int id, {
    required bool openToMentor,
  }) async {
    try {
      final res = await _api.put(
        ApiEndpoints.toggleMentor(id),
        data: {'open_to_mentor': openToMentor},
      );
      await fetchAlumni();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Mentor status updated!',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(e, 'Failed to update mentor toggle.'),
      };
    }
  }

  Future<Map<String, dynamic>> adminCreateMember(
    Map<String, dynamic> payload,
  ) async {
    try {
      final res = await _api.post(ApiEndpoints.alumniList, data: payload);
      await fetchAlumni();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Member added to directory!',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(e, 'Failed to add member.'),
      };
    }
  }

  Future<Map<String, dynamic>> adminDeleteMember(int id) async {
    try {
      final res = await _api.delete(ApiEndpoints.deleteAlumni(id));
      _allAlumni.removeWhere((a) => a.id == id);
      notifyListeners();
      await fetchAlumni();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Member removed from directory.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(e, 'Failed to delete member.'),
      };
    }
  }
}
