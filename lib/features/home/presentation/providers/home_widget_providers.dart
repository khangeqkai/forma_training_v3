import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/home_widget_repository_impl.dart';
import '../../domain/entities/home_widget_entity.dart';
import '../../domain/repositories/home_widget_repository.dart';
import '../../domain/services/home_widget_order_service.dart';

part 'home_widget_providers.g.dart';

/// Provides the home widget order service
@riverpod
HomeWidgetOrderService homeWidgetOrderService(Ref ref) {
  return const HomeWidgetOrderService();
}

/// Provides the home widget repository
@riverpod
HomeWidgetRepository homeWidgetRepository(Ref ref) {
  return HomeWidgetRepositoryImpl(
    orderService: ref.read(homeWidgetOrderServiceProvider),
  );
}

/// Async provider for home widgets - auto-loads and watches for changes
@riverpod
Future<List<HomeWidgetEntity>> homeWidgets(Ref ref) async {
  final repository = ref.read(homeWidgetRepositoryProvider);
  return await repository.getHomeWidgets();
}
