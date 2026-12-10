import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/features/analytics/domain/entities/session_filter_entity.dart';

void main() {
  final day = DateTime(2026, 12, 10);

  test('the whole end day is in the range', () {
    final filter = SessionFilterEntity(startDate: day, endDate: day);
    expect(filter.rangeEndExclusive, DateTime(2026, 12, 11));
    expect(
        filter.matches(
            sessionRating: 'easy',
            deviceId: null,
            time: DateTime(2026, 12, 10, 23, 30)),
        isTrue);
    expect(
        filter.matches(
            sessionRating: 'easy', deviceId: null, time: DateTime(2026, 12, 11)),
        isFalse);
  });

  test('rating and device filter training sessions too', () {
    const filter = SessionFilterEntity(sessionRating: 'hard', deviceId: 'd1');
    expect(filter.matches(sessionRating: 'hard', deviceId: 'd1', time: day),
        isTrue);
    expect(filter.matches(sessionRating: 'easy', deviceId: 'd1', time: day),
        isFalse);
    expect(filter.matches(sessionRating: 'hard', deviceId: 'd2', time: day),
        isFalse);
  });
}
