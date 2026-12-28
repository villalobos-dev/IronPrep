import 'package:flutter_test/flutter_test.dart';
import 'package:ironprep/features/profile/domain/profile_limits.dart';

void main() {
  test('every limit accepts its two ends and nothing outside them', () {
    for (final limits in ProfileLimits.values) {
      expect(limits.accepts(limits.min - 1), isFalse, reason: limits.name);
      expect(limits.accepts(limits.min.toDouble()), isTrue);
      expect(limits.accepts(limits.max.toDouble()), isTrue);
      expect(limits.accepts(limits.max + 1), isFalse, reason: limits.name);
      expect(limits.accepts(null), isFalse);
    }
  });
}
