import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_widget_entity.freezed.dart';

@freezed
class HomeWidgetEntity with _$HomeWidgetEntity {
  const factory HomeWidgetEntity({
    required String id,
    required String title,
    required int order,
  }) = _HomeWidgetEntity;

  const HomeWidgetEntity._();

  /// Default home widgets in their original order
  static List<HomeWidgetEntity> get defaultWidgets => [
    const HomeWidgetEntity(
      id: 'best_max_pull',
      title: 'Best Max Pull',
      order: 0,
    ),
    const HomeWidgetEntity(
      id: 'seven_day_effort',
      title: '7-Day Effort',
      order: 1,
    ),
    const HomeWidgetEntity(
      id: 'max_pull_chart',
      title: 'Max Pull Chart',
      order: 2,
    ),
    const HomeWidgetEntity(
      id: 'session_rating_chart',
      title: 'Session Ratings',
      order: 3,
    ),
    const HomeWidgetEntity(
      id: 'device_usage_chart',
      title: 'Device Usage',
      order: 4,
    ),
  ];

  /// Create a copy with updated order
  HomeWidgetEntity withOrder(int newOrder) {
    return copyWith(order: newOrder);
  }
}
