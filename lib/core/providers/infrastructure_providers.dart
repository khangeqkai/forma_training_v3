import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/network_service.dart';

part 'infrastructure_providers.g.dart';

/// Infrastructure provider for Supabase client
/// This belongs in core/infrastructure as it's an external service dependency
/// that should be abstracted away from presentation and domain layers
@riverpod
SupabaseClient supabaseClient(Ref ref) {
  return Supabase.instance.client;
}

/// Network service provider for handling connectivity and network operations
@riverpod
NetworkService networkService(Ref ref) {
  return NetworkService();
}