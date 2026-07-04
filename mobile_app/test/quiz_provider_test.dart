import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neer/models/quiz_question.dart';
import 'package:neer/providers/data_providers.dart';
import 'package:neer/providers/quiz_provider.dart';

/// Fixture questions — the quiz now sources its list from
/// [quizQuestionsProvider], so tests override it rather than hitting the API.
const _questions = [
  QuizQuestion(question: 'Q1', subtitle: 's', reassure: 'r', options: ['a', 'b']),
  QuizQuestion(question: 'Q2', subtitle: 's', reassure: 'r', options: ['a', 'b']),
  QuizQuestion(question: 'Q3', subtitle: 's', reassure: 'r', options: ['a', 'b']),
];

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer(
      overrides: [
        quizQuestionsProvider.overrideWith((ref) async => _questions),
      ],
    );
    // Resolve the future so quizProvider builds with questions loaded.
    await container.read(quizQuestionsProvider.future);
  });
  tearDown(() => container.dispose());

  QuizState read() => container.read(quizProvider);
  QuizNotifier notifier() => container.read(quizProvider.notifier);

  test('starts at the first question with nothing selected', () {
    expect(read().currentIndex, 0);
    expect(read().selected, isNull);
    expect(read().canAdvance, isFalse);
    expect(read().isFirst, isTrue);
  });

  test('selecting an option enables advancing and records the answer', () {
    notifier().select(1);
    expect(read().selected, 1);
    expect(read().canAdvance, isTrue);
    expect(read().answers[0], 1);
  });

  test('next() advances and returns true only after the final question', () {
    for (var i = 0; i < read().total - 1; i++) {
      notifier().select(0);
      expect(notifier().next(), isFalse);
    }
    // On the last question now.
    expect(read().isLast, isTrue);
    notifier().select(0);
    expect(notifier().next(), isTrue);
  });

  test('previous() returns true (exit) only at the first question', () {
    expect(notifier().previous(), isTrue); // already first → exit
    notifier().select(0);
    notifier().next();
    expect(read().currentIndex, 1);
    expect(notifier().previous(), isFalse);
    expect(read().currentIndex, 0);
  });

  test('restart() clears answers and index', () {
    notifier().select(2);
    notifier().next();
    notifier().restart();
    expect(read().currentIndex, 0);
    expect(read().answers, isEmpty);
  });

  test('progress is monotonic from 1/total to 1.0', () {
    expect(read().progress, closeTo(1 / read().total, 1e-9));
    notifier().select(0);
    notifier().next();
    expect(read().progress, closeTo(2 / read().total, 1e-9));
  });
}
