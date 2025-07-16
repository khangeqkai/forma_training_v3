import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../widgets/lists_page.dart';
import '../../../../widgets/list_item_dialog.dart';
import '../../../../core/services/logger_service.dart';

void _showAddDialog(BuildContext context) async {
  LoggerService.logUserAction(
    action: 'add_list_dialog_opened',
    feature: 'home',
    context: {'trigger': 'fab_pressed'},
  );
  
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return const ListItemDialog();
    },
  );
}

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    LoggerService.logUserAction(
      action: 'page_accessed',
      feature: 'home',
      context: {
        'page_type': 'main_home_tab',
        'user_intent': 'view_home',
        'access_method': 'bottom_navigation',
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo Lists'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false,
      ),
      body: const ListsWidget(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialog(context);
        },
        tooltip: 'Create List',
        child: const Icon(Icons.add),
      ),
    );
  }

}