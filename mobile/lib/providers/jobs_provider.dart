import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/job_model.dart';

class JobsProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();

  // Instant pre-cached jobs for zero-delay Frame 1 rendering
  static final List<JobModel> _defaultJobs = [
    JobModel(
      id: 1,
      title: 'Senior Newsroom Producer & Anchor',
      company: 'BBC News Hindi',
      location: 'New Delhi (Hybrid)',
      jobType: 'Full-time',
      experience: '3-5 Years',
      salary: '₹12 - ₹18 LPA',
      deadline: 'Nov 30, 2026',
      description:
          'Seeking an experienced producer to spearhead prime-time ground reporting and digital broadcast stories. Priority consideration for MCU journalism alumni.',
      referralAlumnusName: 'Mayank Gupta (Batch of 2012)',
      referralRole: 'Executive Producer',
    ),
    JobModel(
      id: 2,
      title: 'Lead Mobile App Developer (Flutter/Dart)',
      company: 'Times Internet',
      location: 'Noida / Remote',
      jobType: 'Full-time',
      experience: '2-4 Years',
      salary: '₹14 - ₹22 LPA',
      deadline: 'Dec 15, 2026',
      description:
          'Architect and deliver next-gen news and media streaming apps with millions of active readers. MCU Computer Science / IT grads preferred.',
      referralAlumnusName: 'Priyanka Sharma (Batch of 2015)',
      referralRole: 'Tech Director',
    ),
    JobModel(
      id: 3,
      title: 'Brand Communications Specialist',
      company: 'Edelman PR',
      location: 'Mumbai (In-office)',
      jobType: 'Full-time',
      experience: '1-3 Years',
      salary: '₹8 - ₹12 LPA',
      deadline: 'Dec 05, 2026',
      description:
          'Design press communication, influencer outreach, and corporate reputation campaigns for Fortune 500 tech clients.',
      referralAlumnusName: 'Ananya Deshmukh (Batch of 2018)',
      referralRole: 'PR Lead',
    ),
  ];

  List<JobModel> _allJobs = List.from(_defaultJobs);
  bool isLoading = false;
  String selectedFilter = 'All';

  List<JobModel> get allJobs => _allJobs;

  List<JobModel> get filteredJobs {
    if (selectedFilter == 'All') return _allJobs;
    return _allJobs
        .where((j) =>
            j.jobType.toLowerCase().contains(selectedFilter.toLowerCase()) ||
            j.location.toLowerCase().contains(selectedFilter.toLowerCase()))
        .toList();
  }

  JobsProvider({bool fetchOnInit = true}) {
    if (fetchOnInit) {
      fetchJobs();
    }
  }

  void setFilter(String f) {
    selectedFilter = f;
    notifyListeners();
  }

  Future<void> fetchJobs({bool forceRediscover = false}) async {
    try {
      if (forceRediscover) {
        await _api.rediscoverGateway();
      }
      final res = await _api.get(ApiEndpoints.jobsList);
      if (res.statusCode == 200 && res.data != null) {
        final List list;
        if (res.data is List) {
          list = res.data;
        } else if (res.data is Map && res.data['data'] is List) {
          list = res.data['data'];
        } else if (res.data is Map && res.data['jobs'] is List) {
          list = res.data['jobs'];
        } else {
          list = [];
        }

        if (list.isNotEmpty) {
          _allJobs = list
              .map((e) => JobModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          isLoading = false;
          notifyListeners();
          return;
        }
      }
    } catch (_) {}

    if (_allJobs.isEmpty) {
      _allJobs = List.from(_defaultJobs);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> applyForJob({
    required JobModel job,
    required String applicantName,
    required String applicantEmail,
    String portfolioUrl = '',
    String coverNote = '',
  }) async {
    try {
      final res = await _api.post(
        ApiEndpoints.jobApply,
        data: {
          'job_id': job.id,
          'job_title': job.title,
          'company_name': job.company,
          if (job.referralAlumnusName != null)
            'alumni_name': job.referralAlumnusName,
          'applicant_name': applicantName.trim(),
          'applicant_email': applicantEmail.trim(),
          'portfolio_url': portfolioUrl.trim(),
          'cover_note': coverNote.trim(),
        },
      );

      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Referral application submitted for ${job.title}!';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to submit job referral application.',
        ),
      };
    }
  }

  List<JobModel> jobsPostedBy({required int userId, required String userName}) {
    final normalizedName = userName.trim().toLowerCase();
    return _allJobs.where((job) {
      if (job.postedByUserId != null && job.postedByUserId == userId) {
        return true;
      }
      final ref = (job.referralAlumnusName ?? '').trim().toLowerCase();
      return normalizedName.isNotEmpty && ref.isNotEmpty && ref.contains(normalizedName);
    }).toList();
  }

  Future<Map<String, dynamic>> createJob({
    required String title,
    required String companyName,
    required String description,
    String location = 'Bhopal / Hybrid',
    String jobType = 'Full-time',
    String experienceRequired = '1-3 Years',
    String salaryRange = 'Competitive',
    String? deadlineDate,
    String? referralAlumnusName,
    String? referralRole,
    String? authorEmail,
    int? postedByUserId,
  }) async {
    try {
      final res = await _api.post(
        ApiEndpoints.createJob,
        data: {
          'title': title.trim(),
          'company_name': companyName.trim(),
          'description': description.trim(),
          'location': location.trim(),
          'job_type': jobType.trim(),
          'experience_required': experienceRequired.trim(),
          'salary_range': salaryRange.trim(),
          if (deadlineDate != null && deadlineDate.trim().isNotEmpty)
            'deadline_date': deadlineDate.trim(),
          if (referralAlumnusName != null && referralAlumnusName.trim().isNotEmpty)
            'referral_alumnus_name': referralAlumnusName.trim(),
          if (referralRole != null && referralRole.trim().isNotEmpty)
            'referral_role': referralRole.trim(),
          if (authorEmail != null && authorEmail.trim().isNotEmpty)
            'author_email': authorEmail.trim(),
          'posted_by_user_id': ?postedByUserId,
        },
      );
      await fetchJobs();
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Job opportunity posted successfully!';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to publish job opening.',
        ),
      };
    }
  }

  Future<Map<String, dynamic>> deleteJob(
    int jobId, {
    String? requesterEmail,
  }) async {
    try {
      final res = await _api.delete(
        ApiEndpoints.deleteJob(jobId),
        queryParameters: {
          if (requesterEmail != null && requesterEmail.trim().isNotEmpty)
            'requester_email': requesterEmail.trim(),
        },
      );
      _allJobs.removeWhere((j) => j.id == jobId);
      notifyListeners();
      await fetchJobs();
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Job opportunity deleted.';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to delete job opening.',
        ),
      };
    }
  }

  Future<List<Map<String, dynamic>>> fetchApplications({
    required String role,
    String? email,
  }) async {
    try {
      final params = <String, dynamic>{'role': role};
      if (email != null && email.trim().isNotEmpty) {
        if (role == 'alumni') {
          params['alumni_email'] = email.trim();
        } else {
          params['applicant_email'] = email.trim();
        }
      }
      final res = await _api.get(
        ApiEndpoints.jobApplications,
        queryParameters: params,
      );
      if (res.statusCode == 200 && res.data is List) {
        return (res.data as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
      if (res.statusCode == 200 && res.data is Map && res.data['applications'] is List) {
        return (res.data['applications'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>> updateApplicationStatus({
    required int applicationId,
    required String status,
  }) async {
    try {
      final res = await _api.put(
        ApiEndpoints.jobApplicationStatus(applicationId),
        data: {'status': status},
      );
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Application status updated to $status.';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to update application status.',
        ),
      };
    }
  }

  Future<Map<String, dynamic>> deleteApplication(int applicationId) async {
    try {
      final res = await _api.delete(ApiEndpoints.deleteJobApplication(applicationId));
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Application withdrawn.';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to withdraw application.',
        ),
      };
    }
  }

  Future<List<JobModel>> adminFetchAllJobs() async {
    try {
      final res = await _api.get(
        ApiEndpoints.jobsList,
        queryParameters: {'status': 'all'},
      );
      if (res.statusCode == 200 && res.data is List) {
        return (res.data as List)
            .map((e) => JobModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return List.from(_allJobs);
  }

  Future<Map<String, dynamic>> adminUpdateJobStatus(
    int jobId,
    String status,
  ) async {
    try {
      final res = await _api.put(
        ApiEndpoints.updateJobStatus(jobId),
        data: {'status': status},
      );
      await fetchJobs();
      return {
        'success': true,
        'message': (res.data is Map ? res.data['message'] : null)?.toString() ??
            'Job status updated to $status.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Failed to update job status.',
        ),
      };
    }
  }
}
