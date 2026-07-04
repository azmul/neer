import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:neer/core/theme/theme.dart';
import 'package:neer/core/utils/bengali_numbers.dart';
import 'package:neer/models/models.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/widgets/widgets.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(reportsProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('রেকর্ড'),
              const SizedBox(height: 6),
              const ScreenTitle('আপনার রিপোর্ট'),
              const SizedBox(height: 4),
              const MutedText(
                'এক জায়গায় সব নিরাপদে — শুধু আপনি ও আপনার ডাক্তার দেখতে পান।',
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: _UploadBox(),
              ),
              AsyncValueView(
                value: reports,
                data: (r) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < r.files.length; i++)
                      FadeSlideIn(
                        delay: Duration(milliseconds: 60 * i),
                        child: _FileRow(file: r.files[i]),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _DoctorNote(note: r.note),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadBox extends ConsumerStatefulWidget {
  const _UploadBox();

  @override
  ConsumerState<_UploadBox> createState() => _UploadBoxState();
}

class _UploadBoxState extends ConsumerState<_UploadBox> {
  bool _busy = false;

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      withData: true,
    );
    final file = result?.files.singleOrNull;
    final bytes = file?.bytes;
    if (file == null || bytes == null) return;

    final ext = (file.extension ?? '').toLowerCase();
    final contentType = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      _ => 'image/jpeg',
    };

    setState(() => _busy = true);
    try {
      await ref.read(repositoryProvider).uploadReport(
            title: file.name,
            bytes: bytes,
            filename: file.name,
            contentType: contentType,
          );
      ref.invalidate(reportsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('রিপোর্ট আপলোড হয়েছে 🤍')),
          );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('আপলোড ব্যর্থ। আবার চেষ্টা করুন।')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: _busy ? null : _pickAndUpload,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F8F5),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.sage, width: 1.6),
        ),
        child: Column(
          children: [
            if (_busy)
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.sage,
                ),
              )
            else
              const Text('⬆️', style: TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(
              _busy ? 'আপলোড হচ্ছে…' : 'নতুন রিপোর্ট আপলোড করুন',
              textAlign: TextAlign.center,
              style: AppTypography.body(
                size: 13,
                weight: FontWeight.w600,
                color: AppColors.pine,
              ),
            ),
            Text(
              'ছবি বা PDF · এনক্রিপ্টেড',
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 11.5, color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file});

  final ReportFile file;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(file.emoji, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.title,
                  style: AppTypography.body(
                    size: 13.5,
                    weight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  '${file.date} · ${Bn.of(file.pages)} পৃষ্ঠা',
                  style: AppTypography.body(
                    size: 11.5,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusChip(status: file.status),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final isInterpreted = status == ReportStatus.interpreted;
    final bg = isInterpreted ? AppColors.sageSoft : AppColors.apricotSoft;
    final fg = isInterpreted ? AppColors.pine : AppColors.warmText;
    final label = isInterpreted ? 'ব্যাখ্যা হয়েছে' : 'পর্যালোচনায়';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTypography.body(size: 11, weight: FontWeight.w600, color: fg),
      ),
    );
  }
}

class _DoctorNote extends StatelessWidget {
  const _DoctorNote({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    return NeerCard(
      color: AppColors.blush,
      borderColor: AppColors.apricotSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ডাক্তারের নোট',
            style: AppTypography.body(
              size: 13.5,
              weight: FontWeight.w700,
              color: AppColors.warmText,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            note,
            style: AppTypography.body(
              size: 12.5,
              color: AppColors.inkSoft,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
