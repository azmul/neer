import 'package:json_annotation/json_annotation.dart';

part 'chat_message.g.dart';

/// A single chat bubble in the care-coordinator conversation.
@JsonSerializable()
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.time,
    required this.fromMe,
  });

  final String id;
  final String text;

  /// Timestamp label, e.g. "৬:১৮ PM".
  final String time;

  /// `true` → right-aligned pine bubble (`.bub.me`); `false` → left white.
  final bool fromMe;

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);
  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);
}
