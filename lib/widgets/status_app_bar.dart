import 'package:flutter/material.dart';
import 'package:powersync/powersync.dart';
import 'package:forma_training/widgets/fts_search_delegate.dart';
import '../powersync.dart';

class StatusAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;

  const StatusAppBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: db.statusStream,
      initialData: db.currentStatus,
      builder: (context, snapshot) {
        final status = snapshot.data;
        if (status == null) {
          return _makeIcon('Status loading...', Icons.sync);
        }
        final statusIcon = _getStatusIcon(status);

        return AppBar(
          title: title,
          actions: <Widget>[
            IconButton(
              onPressed: () {
                showSearch(context: context, delegate: FtsSearchDelegate());
              },
              icon: const Icon(Icons.search),
            ),
            statusIcon,
          ],
        );
      },
    );
  }
}

Widget _makeIcon(String text, IconData icon) {
  return Tooltip(
      message: text,
      child: SizedBox(width: 40, height: null, child: Icon(icon, size: 24)));
}

Widget _getStatusIcon(SyncStatus status) {
  if (status.anyError != null) {
    // The error message is verbose, could be replaced with something
    // more user-friendly
    if (!status.connected) {
      return _makeIcon(status.anyError?.toString() ?? 'Connection error', Icons.cloud_off);
    } else {
      return _makeIcon(status.anyError?.toString() ?? 'Sync error', Icons.sync_problem);
    }
  } else if (status.connecting) {
    return _makeIcon('Connecting', Icons.cloud_sync_outlined);
  } else if (!status.connected) {
    return _makeIcon('Not connected', Icons.cloud_off);
  } else if (status.uploading && status.downloading) {
    // The status changes often between downloading, uploading and both,
    // so we use the same icon for all three
    return _makeIcon('Uploading and downloading', Icons.cloud_sync_outlined);
  } else if (status.uploading) {
    return _makeIcon('Uploading', Icons.cloud_sync_outlined);
  } else if (status.downloading) {
    return _makeIcon('Downloading', Icons.cloud_sync_outlined);
  } else {
    return _makeIcon('Connected', Icons.cloud_queue);
  }
}
