import 'package:json_annotation/json_annotation.dart';

part 'user_profile.g.dart';

/// The (anonymous) account holder shown on Profile + Partner screens.
@JsonSerializable()
class UserProfile {
  const UserProfile({
    required this.anonId,
    required this.greetingName,
    required this.activePackage,
    required this.daysLeft,
    required this.packagePrice,
    required this.inviteCode,
  });

  /// Anonymous id, e.g. "নীড়-৪৮২১৯".
  final String anonId;

  /// Name used in the home greeting (kept generic for privacy).
  final String greetingName;

  /// Active package label, e.g. "জার্নি প্যাকেজ — সক্রিয়".
  final String activePackage;
  final int daysLeft;

  /// Price label, e.g. "৳২,৫০০/৩ মাস".
  final String packagePrice;

  /// Partner invite code, e.g. "N-৪৮২১৯".
  final String inviteCode;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
  Map<String, dynamic> toJson() => _$UserProfileToJson(this);
}
