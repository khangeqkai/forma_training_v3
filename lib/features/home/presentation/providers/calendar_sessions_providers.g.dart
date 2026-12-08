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
String _$calendarSessionsRepositoryHash() =>
    r'27c7ba1c2924b2fc575b5f2630299f6809b6762f';

/// See also [calendarSessionsRepository].
@ProviderFor(calendarSessionsRepository)
final calendarSessionsRepositoryProvider =
    AutoDisposeProvider<CalendarSessionsRepository>.internal(
  calendarSessionsRepository,
  name: r'calendarSessionsRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$calendarSessionsRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CalendarSessionsRepositoryRef
    = AutoDisposeProviderRef<CalendarSessionsRepository>;
String _$watchCalendarSessionsByDayUseCaseHash() =>
    r'3734b7a416b7da2dcf54d505773c435785e84447';

/// See also [watchCalendarSessionsByDayUseCase].
@ProviderFor(watchCalendarSessionsByDayUseCase)
final watchCalendarSessionsByDayUseCaseProvider =
    AutoDisposeProvider<WatchCalendarSessionsByDayUseCase>.internal(
  watchCalendarSessionsByDayUseCase,
  name: r'watchCalendarSessionsByDayUseCaseProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$watchCalendarSessionsByDayUseCaseHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WatchCalendarSessionsByDayUseCaseRef
    = AutoDisposeProviderRef<WatchCalendarSessionsByDayUseCase>;
String _$calendarSessionsByDayHash() =>
    r'204cbab7b5e7c0d194aea6664999a0f166c97a63';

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
