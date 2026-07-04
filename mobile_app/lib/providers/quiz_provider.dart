import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_question.dart';
import 'data_providers.dart';

/// Immutable state of the screening quiz.
class QuizState {
  const QuizState({
    this.questions = const [],
    this.currentIndex = 0,
    this.answers = const {},
  });

  /// Questions fetched from the backend (empty until loaded).
  final List<QuizQuestion> questions;

  /// Zero-based index of the visible question.
  final int currentIndex;

  /// Map of questionIndex → selected option index.
  final Map<int, int> answers;

  int get total => questions.length;
  QuizQuestion get current => questions[currentIndex];

  /// Selected option for the current question, or `null`.
  int? get selected => answers[currentIndex];

  bool get isLast => currentIndex == total - 1;
  bool get isFirst => currentIndex == 0;
  bool get canAdvance => selected != null;

  /// Fraction complete (drives the progress bar): (index+1)/total.
  double get progress => total == 0 ? 0 : (currentIndex + 1) / total;

  /// Questions remaining (including the current one).
  int get remaining => total - currentIndex;

  QuizState copyWith({
    List<QuizQuestion>? questions,
    int? currentIndex,
    Map<int, int>? answers,
  }) {
    return QuizState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
    );
  }
}

/// Drives the multi-step quiz (selection, next/prev, restart).
///
/// Questions come from [quizQuestionsProvider]; the notifier rebuilds with a
/// clean slate once they resolve (the screen shows a loader until then).
class QuizNotifier extends Notifier<QuizState> {
  @override
  QuizState build() {
    final questions = ref.watch(quizQuestionsProvider).valueOrNull ?? const [];
    return QuizState(questions: questions);
  }

  /// Restart from question one with a clean slate.
  void restart() => state = QuizState(questions: state.questions);

  void select(int optionIndex) {
    state = state.copyWith(
      answers: {...state.answers, state.currentIndex: optionIndex},
    );
  }

  /// Advance; returns `true` when the quiz is finished (caller navigates).
  bool next() {
    if (!state.canAdvance) return false;
    if (state.isLast) return true;
    state = state.copyWith(currentIndex: state.currentIndex + 1);
    return false;
  }

  /// Go back; returns `true` when already at the first question (caller exits).
  bool previous() {
    if (state.isFirst) return true;
    state = state.copyWith(currentIndex: state.currentIndex - 1);
    return false;
  }
}

final quizProvider =
    NotifierProvider<QuizNotifier, QuizState>(QuizNotifier.new);
