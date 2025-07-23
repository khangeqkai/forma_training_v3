import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/app_lifecycle_manager.dart';

part 'app_lifecycle_provider.g.dart';

@Riverpod(keepAlive: true)
AppLifecycleManager appLifecycleManager(Ref ref) {
  final manager = AppLifecycleManager(ref);
  
  ref.onDispose(() {
    manager.dispose();
  });
  
  return manager;
}