import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../powersync.dart';

export '../../powersync.dart' show UploadDiscard;

/// Each time queued changes had to be discarded because the server refused
/// them for good (see [uploadDiscards]).
final uploadDiscardsProvider =
    StreamProvider<UploadDiscard>((ref) => uploadDiscards);

/// Each time syncing could not be started after a sign-in (see
/// [syncStartFailures]).
final syncStartFailuresProvider =
    StreamProvider<Object>((ref) => syncStartFailures);
