import 'package:flutter_test/flutter_test.dart';
import 'package:forma_training/powersync.dart';

void main() {
  group('requireUploadSession', () {
    test('a missing session is retried, never treated as a data error', () {
      expect(
        () => requireUploadSession(sessionUserId: null, rowUserId: 'a'),
        throwsA(isA<UploadSessionUnavailable>()),
      );
      expect(
        () => requireUploadSession(sessionUserId: null, rowUserId: null),
        throwsA(isA<UploadSessionUnavailable>()),
      );
    });

    test("another user's session may not upload the rows", () {
      expect(
        () => requireUploadSession(sessionUserId: 'b', rowUserId: 'a'),
        throwsA(isA<UploadSessionUnavailable>()),
      );
    });

    test('the owner, or a change that names no owner, may upload', () {
      requireUploadSession(sessionUserId: 'a', rowUserId: 'a');
      requireUploadSession(sessionUserId: 'a', rowUserId: null);
    });
  });

  test('only integrity, data and privilege errors are fatal', () {
    expect(isFatalUploadCode('42501'), isTrue);
    expect(isFatalUploadCode('23505'), isTrue);
    expect(isFatalUploadCode('22P02'), isTrue);
    expect(isFatalUploadCode('PGRST301'), isFalse);
    expect(isFatalUploadCode('08006'), isFalse);
    expect(isFatalUploadCode(null), isFalse);
  });
}
