import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:taskflow/app/taskflow_app.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('TaskFlow abre el listado', (tester) async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Tarea uno',
          description: 'Descripción',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
      ]),
    );
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nueva tarea'), findsOneWidget);
    expect(find.text('Tarea uno'), findsOneWidget);
  });
}
