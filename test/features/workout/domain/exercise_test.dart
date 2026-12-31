import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/workout/domain/exercise.dart';

void main() {
  const pullUp = Exercise(
    id: 1,
    name: 'Pull-Up',
    aliases: ['Chin Over Bar', 'Dominada'],
    primaryMuscles: [Muscle.back],
  );

  test('the search finds the name and the aliases', () {
    for (final search in ['pull', 'PULL UP', 'up pull', 'dominada', ' ', '']) {
      expect(pullUp.matches(search), isTrue, reason: search);
    }
  });

  test('every word must be in the same name', () {
    expect(pullUp.matches('squat'), isFalse);
    expect(pullUp.matches('pull bar'), isFalse);
  });
}
