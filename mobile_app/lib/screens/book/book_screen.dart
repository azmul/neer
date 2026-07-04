import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import '../../core/router/route_names.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/bengali_numbers.dart';
import '../../models/models.dart';
import '../../providers/booking_provider.dart';
import '../../providers/data_providers.dart';
import '../../widgets/widgets.dart';

/// Consultation booking: pick a specialist, a time slot, then confirm + pay.
class BookScreen extends ConsumerWidget {
  const BookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final booking = ref.watch(bookingProvider);
    final bn = ref.read(bookingProvider.notifier);
    final doctors = ref.watch(doctorsProvider);
    final slots = ref.watch(slotsProvider);

    // Label of the selected slot, resolved against the loaded slot list.
    String? slotLabel;
    final loadedSlots = slots.valueOrNull;
    if (booking.slotId != null && loadedSlots != null) {
      for (final s in loadedSlots) {
        if (s.id == booking.slotId) {
          slotLabel = s.label;
          break;
        }
      }
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionLabel('কনসালটেশন'),
              const SizedBox(height: 6),
              const ScreenTitle('আপনার বিশেষজ্ঞ বেছে নিন'),
              const SizedBox(height: 4),
              const MutedText('সবাই BMDC-নিবন্ধিত ফার্টিলিটি বিশেষজ্ঞ।'),
              const SizedBox(height: 16),

              // Doctors
              AsyncValueView<List<Doctor>>(
                value: doctors,
                data: (docs) => Column(
                  children: [
                    for (var i = 0; i < docs.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 60 * i),
                        child: _DoctorCard(
                          doctor: docs[i],
                          selected: booking.doctorId == docs[i].id,
                          onTap: () => bn.selectDoctor(docs[i].id),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Text(
                'আজকের সময়',
                style: AppTypography.body(
                  size: 13,
                  weight: FontWeight.w600,
                  color: AppColors.pineDeep,
                ),
              ),
              const SizedBox(height: 8),

              // Slots
              AsyncValueView<List<TimeSlot>>(
                value: slots,
                data: (list) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final slot in list)
                      _SlotChip(
                        slot: slot,
                        selected: booking.slotId == slot.id,
                        onTap: slot.available
                            ? () => bn.selectSlot(slot.id)
                            : null,
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 14),
              PaymentRow(label: AppStrings.payment, amount: booking.fee),
              const SizedBox(height: 14),
              NeerButton(
                label: slotLabel != null
                    ? '$slotLabel-এর জন্য নিশ্চিত করুন'
                    : 'সময় বেছে নিন',
                onPressed: booking.slotId != null
                    ? () async {
                        // Persist the booking, then open the video consult.
                        String? apptId;
                        try {
                          final appt =
                              await ref.read(repositoryProvider).bookAppointment(
                                    doctorId: booking.doctorId,
                                    slotId: booking.slotId!,
                                    mode: 'video',
                                  );
                          apptId = appt.id;
                          ref.invalidate(appointmentsProvider);
                        } catch (_) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('বুকিং সম্পন্ন হয়নি। আবার চেষ্টা করুন।'),
                              ),
                            );
                          }
                          return;
                        }
                        if (context.mounted) {
                          context.push('${Routes.call}?appointmentId=$apptId');
                        }
                      }
                    : null,
              ),
              const SizedBox(height: 10),
              const MutedText(
                'অডিও কল ডিফল্ট · চাইলে ভিডিও চালু করতে পারবেন',
                align: TextAlign.center,
                size: 11.5,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.selected,
    required this.onTap,
  });

  final Doctor doctor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: NeerCard(
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        color: selected ? const Color(0xFFF2F7F4) : AppColors.white,
        borderColor: selected ? AppColors.pine : AppColors.line,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.sageSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(doctor.emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctor.name,
                    style: AppTypography.body(
                      size: 15,
                      weight: FontWeight.w600,
                      color: AppColors.pineDeep,
                    ),
                  ),
                  Text(
                    doctor.specialty,
                    style:
                        AppTypography.body(size: 12, color: AppColors.inkSoft),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text.rich(
                        TextSpan(
                          style: AppTypography.body(
                            size: 11,
                            color: AppColors.inkSoft,
                          ),
                          children: [
                            const TextSpan(text: '⭐ '),
                            TextSpan(
                              text: Bn.of(doctor.rating),
                              style: AppTypography.body(
                                size: 11,
                                weight: FontWeight.w700,
                                color: AppColors.pine,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${Bn.of(doctor.experienceYears)} বছর অভিজ্ঞতা',
                        style: AppTypography.body(
                          size: 11,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    doctor.bmdcReg,
                    style: AppTypography.body(
                      size: 10.5,
                      weight: FontWeight.w600,
                      color: AppColors.sage,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({required this.slot, required this.selected, this.onTap});

  final TimeSlot slot;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final unavailable = !slot.available;
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? AppColors.pine : AppColors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: selected ? AppColors.pine : AppColors.line,
          width: 1.5,
        ),
      ),
      child: Text(
        slot.label,
        style: AppTypography.body(
          size: 12.5,
          weight: FontWeight.w600,
          color: selected ? AppColors.white : AppColors.ink,
        ).copyWith(
          decoration: unavailable ? TextDecoration.lineThrough : null,
        ),
      ),
    );

    if (unavailable) return Opacity(opacity: 0.4, child: chip);
    return TapScale(onTap: onTap, child: chip);
  }
}
