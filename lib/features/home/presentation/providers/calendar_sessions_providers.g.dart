// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_sessions_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$calendarSessionsLocalDataSourceHash() =>
    r'2f0dc1243e1ae6573b5f53aab8ebe9b94e0cc13f';

/// See also [calendarSessionsLocalDataSource].
@ProviderFor(calendarSessionsLocalDataSource)
final calendarSessionsLocalDataSourceProvider =
    AutoDisposeProvider<CalendarSessionsLocalDataSource>.internal(
  calendarSessionsLocalDataSource,
  name: r'calendarSessionsLocalDataSourceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$calendarSessionsLocalDataSourceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CalendarSessionsLocalDataSourceRef
    = AutoDisposeProviderRef<CalendarSessionsLocalDataSource>;
String _$calendarSessionsByDayHash() =>
    r'27e27f58538f5f7d1415ccd3ea6c52618747df15';

/// The signed-in user's saved sessions grouped by local calendar day.
/// Updates when a session is saved or deleted.
///
/// Copied from [calendarSessionsByDay].
@ProviderFor(calendarSessionsByDay)
final calendarSessionsByDayProvider = AutoDisposeStreamProvider<
    Map<DateTime, List<CalendarSessionEntity>>>.internal(
  calendarSessionsByDay,
  name: r'calendarSessionsByDayProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$calendarSessionsByDayHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CalendarSessionsByDayRef
    = AutoDisposeStreamProviderRef<Map<DateTime, List<CalendarSessionEntity>>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
