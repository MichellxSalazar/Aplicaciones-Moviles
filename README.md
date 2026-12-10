# TaskFlow

Aplicación móvil en Flutter para organizar actividades académicas y saber cuáles faltan.

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos

Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas

- **Lista:** tarjetas de tareas, botón para actualizar y acción para crear.
- **Detalle:** información completa de la tarea, con acciones para marcarla como completada, editar su título y eliminarla.
- **Formulario:** campos de título, descripción y prioridad.

### Requisitos no funcionales

- La navegación debe tener textos comprensibles.
- Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

## API de tareas

- **API usada:** JSONPlaceholder, una API pública de datos de prueba.
- **URL exacta:** `https://jsonplaceholder.typicode.com/todos?userId=2`
- **Parámetro `userId`:** limita los resultados a las tareas de un usuario. Está definido en la constante `userId` de `TaskApiService`. **Valor elegido: 2.** Cambié el valor inicial (1) y comprobé que la API devuelve las tareas de ese usuario.
- **Campos que llegan de la API:** `userId`, `id`, `title` y `completed` (que TaskFlow guarda como `isCompleted`).
- **Valores que TaskFlow completa por defecto:** `description` ("Sin descripción (API)") y `priority` ("Sin prioridad (API)"). No vienen del servidor.
- **Marcar una tarea como completada es local:** solo cambia la copia en memoria. JSONPlaceholder no guarda cambios, así que al actualizar o reiniciar la app la marca desaparece.

### Endpoints que usa TaskFlow

| Acción | Método y ruta | Datos que se envían |
|---|---|---|
| Listar tareas | `GET /todos?userId=2` | Ninguno |
| Crear tarea | `POST /todos` | `title`, `completed`, `userId` |
| Editar título | `PATCH /todos/{id}` | `title`, `completed` |
| Eliminar tarea | `DELETE /todos/{id}` | Ninguno |

> **Nota: JSONPlaceholder simula las escrituras.** Los métodos POST, PATCH y DELETE responden con un código de éxito y devuelven datos de ejemplo, pero el servidor no guarda nada. Una tarea creada, editada o eliminada solo cambia en la memoria de la app y, al recargar la lista o reiniciar, vuelve a mostrarse el estado original de la API.

La descripción y la prioridad no existen en la API, así que son solo locales.

## Crear, editar y eliminar tareas

- **Crear:** el botón **Nueva tarea** abre el formulario. Si los datos son válidos, `TasksViewModel.createTask` llama al Repository, que hace el POST. La lista se actualiza y se muestra "Tarea creada" solo después de que la operación termina bien. Si falla, se muestra "No se pudo crear la tarea" y la lista no cambia.
- **Editar:** en el detalle, el botón **Editar título** abre un diálogo. El título debe tener al menos 3 caracteres; si se cancela o es muy corto, no se hace nada. Al guardar se llama a `updateTask` con una copia de la tarea (`copyWith`) y se muestra "Tarea actualizada" solo tras la respuesta correcta; si falla, "No se pudo actualizar".
- **Eliminar:** el ícono de papelera del detalle abre un diálogo de confirmación. Solo si se confirma se llama a `deleteTask`, y al terminar se vuelve a la lista. Si falla, se muestra "No se pudo eliminar la tarea" y la tarea se conserva.

La lista y el detalle comparten el mismo `TasksViewModel`, por eso un cambio hecho en una pantalla se ve en la otra.

## Estados de la lista

La pantalla "Mis tareas" distingue cuatro situaciones. `TasksViewModel` guarda el estado (`isLoading`, `errorMessage` y `isEmpty`) y la vista lo dibuja con `context.watch`.

| Estado | Qué se muestra | Cómo lo provoqué |
|---|---|---|
| Carga | Indicador circular de progreso con el texto "Cargando tus entregas..." | Al abrir la app o pulsar Actualizar. Para verlo con más calma, limité la velocidad de red en DevTools de Chrome → Network → Slow 3G. No agregué esperas artificiales al código. |
| Éxito | Una tarjeta por cada tarea | Con internet y un `userId` válido (2). |
| Vacío | "Aún no tienes entregas registradas." y botón **Volver a consultar** | Cambié temporalmente `userId` a 9999 en `TaskApiService`, reinicié la app y la API respondió con una lista vacía. Luego restauré el valor válido (2). |
| Error | "No pudimos traer tus entregas. Revisa tu conexión." y botón **Intentar de nuevo** | Desactivé internet en el navegador, con la pestaña Network en "Offline", y pulsé Actualizar. |

**Intentar de nuevo:** después del error, reactivé internet y pulsé **Intentar de nuevo**. La lista volvió sin reiniciar la app, porque el botón vuelve a llamar a `loadTasks()`.

**Diferencia entre vacío y error:** una lista vacía es una respuesta válida del servidor. Un error significa que no se sabe qué tareas hay. Por eso el vacío ofrece **Volver a consultar** y el error ofrece **Intentar de nuevo**.

**Actualizar:** el botón de la barra superior y el gesto de deslizar hacia abajo (RefreshIndicator) vuelven a consultar el servidor. Una tarea marcada como completada puede volver a su valor original, porque el cambio es solo local.

## Preferencias del usuario

- **Qué se guarda:** solo el nombre que se muestra en el título de la lista. Si todavía no hay un nombre guardado, se usa "Estudiante".
- **Dónde se cambia:** el ícono de engranaje de la lista abre **Configuración**. Ahí se escribe el nombre y se pulsa **Guardar**. Al volver, el título se actualiza sin reiniciar la app.
- **Cómo se guarda:** `UserPreferences` usa `SharedPreferencesAsync` con la clave `user_name`. El valor se conserva al cerrar y volver a abrir la app (lo comprobé en el emulador Android).
- **Es una preferencia local, no una sesión autenticada.** TaskFlow no tiene inicio de sesión ni tokens, y JSONPlaceholder no exige autenticación. No se guardan contraseñas ni datos sensibles.