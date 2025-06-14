import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/navigation_controller.dart';
import '../../domain/entities/navigation_state.dart';

part 'navigation_providers.g.dart';

@riverpod
AppTab currentTab(Ref ref) {
  return ref.watch(navigationControllerProvider).currentTab;
}

@riverpod
int currentTabIndex(Ref ref) {
  return ref.watch(navigationControllerProvider).currentIndex;
}