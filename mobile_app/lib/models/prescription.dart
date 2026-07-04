import 'package:json_annotation/json_annotation.dart';

import 'medication.dart';

part 'prescription.g.dart';

/// A digital e-prescription issued after a consultation.
@JsonSerializable()
class Prescription {
  const Prescription({
    required this.title,
    required this.date,
    required this.consultationNo,
    required this.doctorName,
    required this.doctorCredentials,
    required this.bmdcReg,
    required this.medications,
    required this.signature,
    required this.nextCall,
  });

  /// Header title, e.g. "নীড় · ই-প্রেসক্রিপশন".
  final String title;
  final String date;

  /// Consultation reference, e.g. "#১০৪".
  final String consultationNo;
  final String doctorName;
  final String doctorCredentials;
  final String bmdcReg;
  final List<Medication> medications;

  /// Cursive digital-signature name.
  final String signature;

  /// Follow-up note, e.g. "১৪ দিন পর".
  final String nextCall;

  factory Prescription.fromJson(Map<String, dynamic> json) =>
      _$PrescriptionFromJson(json);
  Map<String, dynamic> toJson() => _$PrescriptionToJson(this);
}
