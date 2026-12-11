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
          id: 'max_pull_chart',
          title: 'Max Pull Chart',
          order: 1,
        ),
        const HomeWidgetEntity(
          id: 'session_rating_chart',
          title: 'Session ratings',
          order: 2,
        ),
        const HomeWidgetEntity(
          id: 'device_usage_chart',
          title: 'Device usage',
          order: 3,
        ),
        const HomeWidgetEntity(
          id: 'hand_gap',
          title: 'Hand Gap',
          order: 4,
        ),
        const HomeWidgetEntity(
          id: 'training_load',
          title: 'Last 7 Days',
          order: 5,
        ),
        const HomeWidgetEntity(
          id: 'effort_signal',
          title: 'Effort vs Result',
          order: 6,
        ),
        const HomeWidgetEntity(
          id: 'all_time',
          title: 'All time',
          order: 7,
        ),
      ];

  /// Create a copy with updated order
  HomeWidgetEntity withOrder(int newOrder) {
    return copyWith(order: newOrder);
  }
}
