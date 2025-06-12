import 'package:flutter/material.dart';
import 'package:forma_training/app_config.dart';
import 'package:forma_training/attachments/photo_widget.dart';
import 'package:forma_training/attachments/queue.dart';

import '../models/todo_item.dart';

class TodoItemWidget extends StatelessWidget {
  TodoItemWidget({
    required this.todo,
  }) : super(key: ObjectKey(todo.id));

  final TodoItem todo;

  TextStyle? _getTextStyle(BuildContext context, bool checked) {
    if (!checked) return null;

    return TextStyle(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      decoration: TextDecoration.lineThrough,
    );
  }

  Future<void> deleteTodo(TodoItem todo) async {
    if (todo.photoId != null) {
      attachmentQueue.deleteFile(todo.photoId!);
    }
    await todo.delete();
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
        onTap: () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            todo.toggle();
          });
        },
        leading: Checkbox(
          value: todo.completed,
          onChanged: (_) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              todo.toggle();
            });
          },
        ),
        title: Row(
          children: <Widget>[
            Expanded(
                child: Text(todo.description,
                    style: _getTextStyle(context, todo.completed))),
            IconButton(
              iconSize: 30,
              icon: Icon(
                Icons.delete,
                color: Theme.of(context).colorScheme.error,
              ),
              alignment: Alignment.centerRight,
              onPressed: () {
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  await deleteTodo(todo);
                });
              },
              tooltip: 'Delete Item',
            ),
            AppConfig.supabaseStorageBucket.isEmpty
                ? Container()
                : PhotoWidget(todo: todo),
          ],
        ));
  }
}
