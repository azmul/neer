import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Selection state for the Booking screen (chosen doctor + time slot).
class BookingState {
  const BookingState({required this.doctorId, required this.slotId});

  final String doctorId;
  final String? slotId;

  /// Fixed single-consultation fee from the design.
  int get fee => 600;

  BookingState copyWith({String? doctorId, String? slotId}) => BookingState(
        doctorId: doctorId ?? this.doctorId,
        slotId: slotId ?? this.slotId,
      );
}

class BookingNotifier extends Notifier<BookingState> {
  @override
  BookingState build() => const BookingState(
        // Defaults mirror the prototype: Dr. Farhana, 6:00 slot pre-selected.
        doctorId: 'farhana',
        slotId: 's3',
      );

  void selectDoctor(String id) => state = state.copyWith(doctorId: id);

  void selectSlot(String id) => state = state.copyWith(slotId: id);
}

final bookingProvider =
    NotifierProvider<BookingNotifier, BookingState>(BookingNotifier.new);
