import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('muestra el mensaje de TaskFailure cuando getTasks falla', () async {
    final model = TasksViewModel(
      FakeTaskRepository(
        [],
        error: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );

    await model.loadTasks();

    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.tasks, isEmpty);
    expect(model.isLoading, isFalse); // no queda en espera permanente
  });

  test('muestra mensaje genérico ante un error inesperado', () async {
    final model = TasksViewModel(
      FakeTaskRepository([], error: Exception('boom')),
    );

    await model.loadTasks();

    expect(model.errorMessage, 'Ocurrió un problema inesperado.');
  });
}
