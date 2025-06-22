import 'package:flutter/material.dart';
import 'package:powersync/powersync.dart';

import './list_item.dart';
import './list_item_dialog.dart';
import '../models/todo_list.dart';
import 'guard_by_sync.dart';
import 'status_app_bar.dart';

void _showAddDialog(BuildContext context) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return const ListItemDialog();
    },
  );
}

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const content = ListsWidget();

    final button = FloatingActionButton(
      onPressed: () {
        _showAddDialog(context);
      },
      tooltip: 'Create List',
      child: const Icon(Icons.add),
    );

    return Scaffold(
      appBar: const StatusAppBar(title: Text('Todo Lists')),
      body: const Center(child: content),
      floatingActionButton: button,
    );
  }
}

class ListsWidget extends StatelessWidget {
  const ListsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GuardBySync(
      priority: _listsPriority,
      child: StreamBuilder(
        stream: TodoList.watchListsWithStats(),
        builder: (context, snapshot) {
          if (snapshot.data case final todoLists?) {
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              children: todoLists.map((list) {
                return ListItemWidget(list: list);
              }).toList(),
            );
          } else {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
        },
      ),
    );
  }

  static final _listsPriority = BucketPriority(1);
}
