# TaskFlow

Aplicación móvil en Flutter para organizar mis entregas académicas y saber cuáles me faltan.

> **Estado del proyecto:** las tareas se leen de JSONPlaceholder, una API pública de prueba. Crear, editar, eliminar y marcar como completada **no se guardan en el servidor**: los cambios solo duran mientras la app está abierta. Más detalles en [API y limitaciones](#api-y-limitaciones).

## Problema y usuario objetivo

**Problema:** llevo varias materias al mismo tiempo y cada semana tengo entregas de proyectos (por ejemplo, las fases de mi app Android con Room, Compose y MVVM). Si las anoto en lugares distintos, olvido cuáles faltan y cuáles ya terminé.

**Usuario objetivo:** estudiante de desarrollo de software que trabaja por entregas semanales y quiere ver en un solo lugar qué le falta, filtrar lo pendiente y registrar nuevas entregas.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero ver todas mis entregas para saber qué tengo pendiente esta semana.
   Criterio: la lista muestra título, prioridad y estado (Pendiente o Completada) de cada entrega.
2. Como estudiante, quiero abrir una entrega para revisar sus datos antes de trabajar en ella.
   Criterio: al tocar una tarjeta se abre el detalle de esa entrega y no de otra.
3. Como estudiante, quiero registrar una entrega nueva apenas me la asignan.
   Criterio: el formulario no deja guardar un título vacío o de menos de 3 caracteres; con datos válidos la entrega aparece en la lista.
4. Como estudiante, quiero corregir el título de una entrega si lo escribí mal.
   Criterio: el título guardado aparece igual en el detalle y en la lista.
5. Como estudiante, quiero eliminar una entrega que ya no necesito.
   Criterio: la app pide confirmación y, al confirmar, la entrega desaparece de la lista.
6. Como estudiante, quiero buscar una entrega y ver solo las pendientes.
   Criterio: la búsqueda no distingue mayúsculas, se combina con "Solo pendientes" y "Limpiar filtros" vuelve a mostrar todo.

### Modelo de datos

`Task`: `id` (entero único), `title` (texto), `description` (texto), `priority` (Alta, Media o Baja), `isCompleted` (verdadero/falso), `userId` (entero que identifica al usuario de prueba).

### Pantallas

- **Lista ("Tareas de *nombre*"):** buscador por título, interruptor "Solo pendientes", botón "Limpiar filtros", tarjetas de tareas, botón para actualizar, engranaje de configuración y botón **Nueva tarea**.
- **Detalle:** información completa de la tarea y acciones para marcarla como completada o pendiente, editar su título y eliminarla (ícono de papelera).
- **Formulario (Nueva tarea):** campos de título, descripción y prioridad.
- **Configuración:** campo "Tu nombre" y botón **Guardar**.

### Requisitos no funcionales

- La navegación tiene textos comprensibles y los botones de solo ícono tienen `tooltip` ("Actualizar tareas", "Configuración", "Eliminar tarea").
- El ícono de estado de cada tarjeta tiene `semanticLabel` ("Completada" o "Pendiente") para lectores de pantalla.
- Un id inexistente muestra "No se encontró esta tarea." en vez de cerrar la app.

## Requisitos

- Flutter SDK con Dart `^3.13.7` (lo indica `pubspec.yaml`).
- Android SDK y un emulador o teléfono Android. Para el emulador: Android Studio → **Device Manager** → ▶️.
- Conexión a internet, porque la lista se descarga de JSONPlaceholder.
- Paquetes que se instalan solos con `flutter pub get`: `go_router`, `provider`, `dio` y `shared_preferences`.

## Instalación

```bash
git clone https://github.com/MichellxSalazar/Aplicaciones-Moviles.git
cd Aplicaciones-Moviles
flutter pub get
flutter devices
flutter run
```

Si `flutter devices` no muestra ningún dispositivo, inicia el emulador, espera a que arranque por completo y vuelve a ejecutarlo. Con varios dispositivos conectados, elige uno con `flutter run -d <id>`.

El permiso de internet ya está declarado en `android/app/src/main/AndroidManifest.xml`. No hace falta configurar claves ni tokens.

## Arquitectura

TaskFlow usa **MVVM** organizado por funcionalidad:

```
View → ViewModel → Repository → TaskApiService → API
```

| Capa | Archivo | Qué hace |
|---|---|---|
| Entrada | `lib/main.dart` | Crea `RemoteTaskRepository` y el `TasksViewModel` con Provider, y arranca la app. **Empieza a leer aquí.** |
| App y rutas | `lib/app/taskflow_app.dart` | `MaterialApp.router` y rutas de `go_router`: `/`, `/task/:id`, `/new` y `/settings`. |
| View | `lib/features/tasks/presentation/task_list_screen.dart` | Lista con sus estados de carga, vacío, error y éxito. |
| View | `lib/features/tasks/presentation/task_search_controls.dart` | Buscador, "Solo pendientes" y "Limpiar filtros". |
| View | `lib/features/tasks/presentation/task_detail_screen.dart` | Detalle, marcar como completada, editar título y eliminar. |
| View | `lib/features/tasks/presentation/task_form_screen.dart` | Formulario con validación para crear tareas. |
| ViewModel | `lib/features/tasks/presentation/tasks_view_model.dart` | Guarda la lista y el estado (`isLoading`, `isSaving`, `errorMessage`, filtros) y avisa a las vistas con `notifyListeners`. |
| Repository | `lib/features/tasks/data/task_repository.dart` | Contrato que usa el ViewModel. |
| Repository | `lib/features/tasks/data/remote_task_repository.dart` | Implementación con la API. Convierte errores de Dio en mensajes claros (`TaskFailure`). |
| Repository | `lib/features/tasks/data/local_task_repository.dart` | Implementación con 5 tareas propias en memoria. Sirve para practicar sin internet; no está activa. |
| Service | `lib/features/tasks/data/task_api_service.dart` | Peticiones HTTP con Dio a JSONPlaceholder. |
| Modelo | `lib/features/tasks/domain/task.dart` | Clase `Task`, `fromJson` y `copyWith`. |
| Núcleo | `lib/core/` | Tema (`app_theme.dart`), errores (`task_failure.dart`) y preferencias (`user_preferences.dart`, `settings_screen.dart`, `user_name_title.dart`). |

La lista y el detalle comparten **el mismo** `TasksViewModel`, por eso un cambio hecho en una pantalla se ve en la otra.

## API y limitaciones

- **API usada:** JSONPlaceholder, una API pública de datos de prueba.
- **URL exacta:** `https://jsonplaceholder.typicode.com/todos?userId=2`
- **Parámetro `userId`:** limita los resultados a las tareas de un usuario. Está en la constante `userId` de `TaskApiService`. **Valor elegido: 2.** Cambié el valor inicial (1) y comprobé que la API devuelve las tareas de ese usuario.
- **Campos que llegan de la API:** `userId`, `id`, `title` y `completed` (que TaskFlow guarda como `isCompleted`).
- **Valores que TaskFlow completa por defecto:** `description` ("Sin descripción (API)") y `priority` ("Sin prioridad (API)"). No vienen del servidor.

### Endpoints que usa TaskFlow

| Acción | Método y ruta | Datos que se envían |
|---|---|---|
| Listar tareas | `GET /todos?userId=2` | Ninguno |
| Crear tarea | `POST /todos` | `title`, `completed`, `userId` |
| Editar título | `PATCH /todos/{id}` | `title`, `completed` |
| Eliminar tarea | `DELETE /todos/{id}` | Ninguno |

### Qué cambios son simulados

- **JSONPlaceholder simula las escrituras.** POST, PATCH y DELETE responden con éxito, pero el servidor no guarda nada. Una tarea creada, editada o eliminada solo cambia en la memoria de la app. Al pulsar Actualizar, deslizar hacia abajo o reiniciar, vuelve a aparecer el estado original de la API.
- **Marcar como completada es solo local:** no se envía al servidor y se pierde al actualizar.
- **La descripción y la prioridad no existen en la API:** las que escribes en el formulario solo se ven mientras la tarea está en memoria.

## Crear, editar y eliminar tareas

- **Crear:** el botón **Nueva tarea** abre el formulario. El título es obligatorio: vacío muestra "Ponle un nombre a tu entrega." y con menos de 3 caracteres muestra "El nombre de la entrega necesita al menos 3 caracteres.". Mientras se envía, **Guardar** queda deshabilitado para no duplicar la tarea. Si todo sale bien, la lista se actualiza y aparece "Tarea creada"; si falla, aparece "No se pudo crear la tarea" y la lista no cambia.
- **Editar:** en el detalle, **Editar título** abre un diálogo. El título debe tener al menos 3 caracteres; si se cancela o es muy corto, no pasa nada. Al guardar se llama a `updateTask` con una copia de la tarea (`copyWith`). Aparece "Tarea actualizada" solo después de la respuesta correcta y "No se pudo actualizar" si falla.
- **Eliminar:** la papelera del detalle abre un diálogo de confirmación. Solo si se confirma se llama a `deleteTask` y se vuelve a la lista. Si falla, aparece "No se pudo eliminar la tarea" y la tarea se conserva.

## Estados de la lista

`TasksViewModel` guarda el estado (`isLoading`, `errorMessage` e `isEmpty`) y la vista lo dibuja con `context.watch`.

| Estado | Qué se muestra | Cómo lo provoqué |
|---|---|---|
| Carga | Indicador circular con "Cargando tus entregas..." | Al abrir la app o pulsar Actualizar. Para verlo con calma limité la red en DevTools de Chrome → Network → Slow 3G. No agregué esperas artificiales al código. |
| Éxito | Una tarjeta por cada tarea, con buscador y filtros | Con internet y un `userId` válido (2). |
| Vacío | "Aún no tienes entregas registradas." y botón **Volver a consultar** | Cambié temporalmente `userId` a 9999 en `TaskApiService`, reinicié la app y la API respondió con una lista vacía. Luego restauré el valor válido (2). |
| Sin resultados | "No hay resultados para estos filtros." | Escribí en el buscador un texto que no coincide con ninguna tarea. |
| Error | El mensaje del error y el botón **Intentar de nuevo** | Desactivé internet (Network → Offline en Chrome, o internet apagado en el emulador) y pulsé Actualizar. |

**Mensajes de error.** `RemoteTaskRepository` distingue el tipo de fallo:

| Situación | Mensaje |
|---|---|
| Sin conexión | "Revisa tu conexión a internet." |
| La API responde con un código de error | "La API respondió con HTTP *código*." |
| El servidor tarda más de 10 segundos | "El servidor tardó demasiado." |
| Llegan datos con formato incorrecto | "La API devolvió datos inesperados." |
| Cualquier otro error | "Ocurrió un problema inesperado." |

**Intentar de nuevo:** después del error reactivé internet y pulsé **Intentar de nuevo**. La lista volvió sin reiniciar la app, porque el botón vuelve a llamar a `loadTasks()`.

**Diferencia entre vacío y error:** una lista vacía es una respuesta válida del servidor; un error significa que no se sabe qué tareas hay. Por eso el vacío ofrece **Volver a consultar** y el error ofrece **Intentar de nuevo**.

**Actualizar:** el botón de la barra superior y el gesto de deslizar hacia abajo (`RefreshIndicator`) vuelven a consultar el servidor.

## Búsqueda y filtros

- **Buscar por título:** filtra mientras escribes y no distingue mayúsculas de minúsculas.
- **Solo pendientes:** oculta las tareas completadas. Se puede combinar con la búsqueda.
- **Limpiar filtros:** borra el texto y apaga "Solo pendientes".
- Los filtros se aplican sobre la lista ya descargada; no hacen otra petición a la API.

## Preferencias del usuario

- **Qué se guarda:** solo el nombre que se muestra en el título de la lista. Si todavía no hay un nombre guardado, se usa "Estudiante".
- **Dónde se cambia:** el engranaje de la lista abre **Configuración**. Ahí se escribe el nombre y se pulsa **Guardar**. Al volver, el título se actualiza sin reiniciar la app.
- **Cómo se guarda:** `UserPreferences` usa `SharedPreferencesAsync` con la clave `user_name`. El valor se conserva al cerrar y volver a abrir la app (lo comprobé en el emulador Android).
- **Es una preferencia local, no una sesión autenticada.** TaskFlow no tiene inicio de sesión ni tokens, y JSONPlaceholder no exige autenticación. No se guardan contraseñas ni datos sensibles.

## Pruebas

```bash
dart format lib test
flutter analyze
flutter test
```

Resultado actual: `flutter analyze` → **No issues found!** y `flutter test` → **All tests passed!** (7 pruebas). Las pruebas usan un repositorio falso (`test/fake_task_repository.dart`), así que funcionan sin internet.

| Archivo | Qué comprueba |
|---|---|
| `test/task_model_test.dart` | `Task.fromJson` convierte `completed` y completa los campos que faltan. |
| `test/tasks_view_model_test.dart` | Lista vacía tras cargar cero tareas, mensaje de `TaskFailure` y mensaje genérico ante un error inesperado. |
| `test/task_widgets_test.dart` | El formulario pide un título y la lista muestra el estado vacío. |
| `test/widget_test.dart` | La app abre el listado con una tarea cargada. |

En la consola de `flutter test` aparece "Error inesperado: Exception: boom". Es normal: lo imprime la prueba que provoca un error a propósito.

## Capturas
| Lista | Detalle |
|---|---|
| ![Lista de tareas](docs/capturas/01-lista.png) | ![Detalle de una tarea](docs/capturas/02-detalle.png) |

| Formulario con validación | Error y reintento |
|---|---|
| ![Formulario de nueva tarea](docs/capturas/03-formulario.png) | ![Estado de error](docs/capturas/04-error.png) |

## Limitaciones conocidas

- Los cambios (crear, editar, eliminar y completar) no son permanentes, porque JSONPlaceholder solo los simula.
- La descripción y la prioridad son locales; las tareas de la API muestran "Sin descripción (API)" y "Sin prioridad (API)".
- Desde el detalle solo se puede editar el título, no la descripción ni la prioridad.
- El nombre del usuario es una preferencia local; no hay cuentas ni inicio de sesión.