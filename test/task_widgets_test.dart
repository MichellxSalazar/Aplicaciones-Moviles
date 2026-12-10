import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fake_task_repository.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  testWidgets('formulario pide un título', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Ponle un nombre a tu entrega.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    expect(find.text('Aún no tienes entregas registradas.'), findsOneWidget);
  });
}
