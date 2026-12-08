import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/platform/file_export.dart';
import '../../domain/usecases/build_session_export_usecase.dart';

part 'session_export_providers.g.dart';

@riverpod
BuildSessionExportUseCase buildSessionExportUsecase(Ref ref) {
  return const BuildSessionExportUseCase();
}

/// Hands a finished export to the platform (share sheet or download).
@riverpod
FileDeliverer fileDeliverer(Ref ref) => FileExport.deliver;
