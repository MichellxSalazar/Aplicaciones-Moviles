# Presentación escrita de TaskFlow

## 1. Proyecto

- **Repositorio:** https://github.com/MichellxSalazar/Aplicaciones-Moviles
- **APK:** [app-release.apk (versión 1.0.0)](https://github.com/MichellxSalazar/Aplicaciones-Moviles/releases/download/v1.0.0/app-release.apk), publicado en la sección *Releases* del repositorio.
- **Problema que resuelve:** llevo varias materias al mismo tiempo y cada semana tengo entregas de proyectos. Si las anoto en lugares distintos, olvido cuáles faltan y cuáles ya terminé. TaskFlow las reúne en una sola lista para buscarlas, filtrar las pendientes y registrar nuevas.
- **Usuario objetivo:** estudiante de desarrollo de software que trabaja por entregas semanales.
- **Historial:** el repositorio muestra más de 16 commits del curso, uno por cada avance autónomo de las sesiones 1 a 16.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)

**Lista:** al abrir la app se descargan las tareas del usuario 2 de la API y se muestran con su prioridad y estado, junto con el buscador y el filtro "Solo pendientes".

![Detalle de una tarea](capturas/02-detalle.png)

**Detalle:** al tocar una tarjeta se abre esa tarea, con las acciones para marcarla como completada, editar su título y eliminarla.

![Formulario y validación](capturas/03-formulario.png)

**Formulario:** al intentar guardar sin un título válido aparece el mensaje de validación y la tarea no se crea.

![Error recuperable y Reintentar](capturas/04-error.png)

**Error:** sin internet, la lista muestra "Revisa tu conexión a internet." y el botón **Intentar de nuevo**, que recupera las tareas sin reiniciar la app al volver la conexión.

## 3. Cómo funciona

- **Arquitectura:** View → ViewModel → Repository → TaskApiService → API. Las pantallas (`task_list_screen`, `task_detail_screen`, `task_form_screen`) leen el estado de un único `TasksViewModel` con Provider. El ViewModel usa `RemoteTaskRepository`, que convierte los errores de red en mensajes claros, y este llama a `TaskApiService`, que hace las peticiones con Dio.
- **API y endpoints utilizados:** JSONPlaceholder, `https://jsonplaceholder.typicode.com`.
  - `GET /todos?userId=2`: listar tareas.
  - `POST /todos`: crear tarea.
  - `PATCH /todos/{id}`: editar el título.
  - `DELETE /todos/{id}`: eliminar tarea.
- **Flujo comprobado en el APK release:** listar las tareas, abrir el detalle, crear una tarea con el formulario (mensaje "Tarea creada"), provocar el error sin internet y recuperar la lista con **Intentar de nuevo**.
- **Pruebas:** `flutter analyze` → *No issues found!*; `flutter test` → *All tests passed!* (7 pruebas de modelo, ViewModel y widgets, que usan un repositorio falso y no necesitan internet).
- **Limitaciones conocidas:**
  - JSONPlaceholder simula las escrituras: crear, editar y eliminar responden con éxito pero no se guardan en el servidor, así que al actualizar la lista vuelve el estado original.
  - Marcar como completada, la descripción y la prioridad son solo locales.
  - El nombre del encabezado es una preferencia local guardada con `shared_preferences`, no una sesión autenticada.