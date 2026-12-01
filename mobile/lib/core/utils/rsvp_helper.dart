import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_colors.dart';
import '../../models/event_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/events_provider.dart';

/// Interactive Alumni E-Pass RSVP registration & ticket pass modal.
Future<void> handleEventRsvp(
  BuildContext context,
  EventModel event, {
  bool isHindi = false,
}) async {
  final user = context.read<AuthProvider>().user;
  final eventsProv = context.read<EventsProvider>();
  final existingPass = eventsProv.confirmedPasses[event.id];

  final nameCtrl = TextEditingController(
    text: existingPass?['name'] ?? user?.name ?? '',
  );
  final emailCtrl = TextEditingController(
    text: existingPass?['email'] ?? user?.email ?? '',
  );
  final phoneCtrl = TextEditingController(text: user?.phone ?? '');
  final batchCtrl = TextEditingController(
    text: existingPass?['batch'] ?? (user?.batchYear ?? 2024).toString(),
  );
  var campus = (user?.campusName?.isNotEmpty ?? false)
      ? user!.campusName!
      : (existingPass?['campus'] ?? 'Bhopal');
  if (!['Bhopal', 'Khandwa', 'Rewa', 'Datia'].contains(campus)) {
    campus = 'Bhopal';
  }
  var guests = existingPass?['guests'] ?? '1';
  if (!['1', '2', '3'].contains(guests)) guests = '1';

  var showPassView = existingPass != null;
  var confirmedTicket = existingPass?['ticketCode'] ?? '';
  var isSubmitting = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (modalCtx, setModalState) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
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
                            showPassView
                                ? (isHindi
                                    ? 'पूर्व छात्र ई-पास जारी!'
                                    : 'Alumni Delegate E-Pass')
                                : (isHindi
                                    ? 'कार्यक्रम RSVP पंजीकरण'
                                    : 'Confirm RSVP Attendance'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.royalNavyDark,
                              fontFamily: 'serif',
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isHindi && (event.hindiTitle?.isNotEmpty ?? false)
                                ? event.hindiTitle!
                                : event.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentSaffron,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F9FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBAE6FD)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_month, size: 14, color: AppColors.primaryNavy),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              event.eventDate,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 14, color: AppColors.accentSaffron),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              event.venue,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                if (!showPassView) ...[
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: isHindi ? 'पूरा नाम *' : 'Full Name *',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: isHindi ? 'ईमेल पता *' : 'Email Address *',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: batchCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'बैच वर्ष *' : 'Batch Year *',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'मोबाइल (वैकल्पिक)' : 'Phone (Optional)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: campus,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'परिसर' : 'Campus',
                          ),
                          items: const ['Bhopal', 'Khandwa', 'Rewa', 'Datia']
                              .map(
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c, maxLines: 1, overflow: TextOverflow.ellipsis),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setModalState(() => campus = v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: guests,
                          decoration: InputDecoration(
                            labelText: isHindi ? 'मेहमान संख्या' : 'Guests',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: '1',
                              child: Text('1 (Self)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: '2',
                              child: Text('2 (With Guest)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            DropdownMenuItem(
                              value: '3',
                              child: Text('3 (Family)', maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setModalState(() => guests = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final name = nameCtrl.text.trim();
                              final email = emailCtrl.text.trim();
                              if (name.isEmpty || !email.contains('@')) {
                                ScaffoldMessenger.of(modalCtx).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppColors.error,
                                    content: Text(
                                      isHindi
                                          ? 'कृपया सही नाम और ईमेल दर्ज करें।'
                                          : 'Please enter valid name and email.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              setModalState(() => isSubmitting = true);
                              final res = await context.read<EventsProvider>().rsvpEvent(
                                event: event,
                                attendeeName: name,
                                attendeeEmail: email,
                                attendeePhone: phoneCtrl.text,
                                batchYear: int.tryParse(batchCtrl.text.trim()),
                                campus: campus,
                                guestCount: int.tryParse(guests) ?? 1,
                              );
                              if (!modalCtx.mounted) return;
                              setModalState(() => isSubmitting = false);
                              if (res['success'] == true) {
                                setModalState(() {
                                  confirmedTicket = res['ticketCode']?.toString() ?? '';
                                  showPassView = true;
                                });
                              } else {
                                ScaffoldMessenger.of(modalCtx).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppColors.error,
                                    content: Text(
                                      res['message']?.toString() ?? 'Could not confirm RSVP.',
                                    ),
                                  ),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentSaffron,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.confirmation_number_outlined, size: 18),
                      label: Text(
                        isSubmitting
                            ? (isHindi ? 'पुष्टि हो रही है...' : 'Confirming RSVP...')
                            : (isHindi ? 'उपस्थिति दर्ज करें व ई-पास पाएं' : 'Confirm Attendance & Get E-Pass'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ] else ...[
                  // Confirmed Alumni Delegate E-Pass
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.accentSaffron, width: 1.8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Text(
                                'MCU ALUMNI DELEGATE E-PASS',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.goldAccent,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.qr_code_2, size: 28, color: AppColors.royalNavyDark),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          confirmedTicket.isNotEmpty ? confirmedTicket : 'ABHYUDAY-2026-CONFIRMED',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const Divider(color: Colors.white24, height: 22),
                        Text(
                          '${nameCtrl.text.trim()} • Batch of ${batchCtrl.text.trim()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${emailCtrl.text.trim()} • $campus • $guests Guest(s)',
                          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setModalState(() => showPassView = false),
                          child: Text(isHindi ? 'नया RSVP जोड़ें' : 'Add Another RSVP'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                          child: Text(isHindi ? 'पूर्ण (Done)' : 'Done'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );
}
