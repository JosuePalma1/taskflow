# Presentación escrita de TaskFlow

## 1. Proyecto

- Repositorio: https://github.com/JosuePalma1/taskflow
- APK: el APK de depuración está en `build/app/outputs/flutter-apk/app-debug.apk` (126.429.071 bytes). La forma de entrega es adjuntarlo en la plataforma del curso; no hay un enlace público de descarga.
- Problema que resuelve: TaskFlow reúne pendientes académicos en una lista para que el estudiante revise qué falta por hacer. Permite consultar el detalle, buscar por título y registrar cambios mientras se usa la aplicación.
- Usuario objetivo: estudiante que organiza actividades y entregas académicas durante la semana.
- Historial: el historial remoto de `main` muestra al menos 16 commits del curso; se verificó en GitHub el 10 de diciembre de 2026.

## 2. Resultado de la aplicación

![Listado de tareas](capturas/01-lista.png)

La lista presenta tareas recibidas de la API con su estado y prioridad.

![Detalle de una tarea](capturas/Captura%201.png)

El detalle de muestra presenta “Leer documentación”, su descripción, prioridad Alta y estado pendiente; esta captura corresponde a datos locales de ejemplo con `userId = 1`, mientras que la lista remota actual consulta `userId = 2`.

![Formulario con validación](capturas/Captura%202.png)

Al dejar el título vacío y escribir una descripción demasiado corta, el formulario muestra sus mensajes de validación.

![Filtro de tareas pendientes](capturas/Captura%204.png)

Al activar **Solo pendientes**, la lista conserva las tareas que no están completadas.

La carpeta todavía no contiene una captura del error de conexión o HTTP ni de la recuperación con **Reintentar**. La cuarta captura es del filtro de pendientes y no se presenta como evidencia de error.

## 3. Cómo funciona

- Arquitectura: Vista → `TasksViewModel` → `TaskRepository` → `RemoteTaskRepository` → `TaskApiService` → JSONPlaceholder.
- Archivos para empezar: `lib/main.dart` configura el repositorio; `lib/app/taskflow_app.dart` define rutas; `lib/features/tasks/presentation/` contiene las pantallas y el ViewModel; `lib/features/tasks/data/` implementa repositorio y solicitudes; `lib/features/tasks/domain/task.dart` define el modelo.
- API base: `https://jsonplaceholder.typicode.com`.
- Endpoints utilizados: `GET /todos?userId=2` para listar, `POST /todos` para crear, `PATCH /todos/{id}` para editar y `DELETE /todos/{id}` para eliminar.
- JSON remoto: `id` (entero), `title` (texto), `completed` (booleano) y `userId` (entero). `Task.fromJson` traduce `completed` a `isCompleted`. Descripción, prioridad y fecha límite son datos locales.
- Flujo que muestra la evidencia: la lista se carga desde el endpoint GET; también se ven el detalle de una tarea de muestra, la validación del formulario y el filtro de pendientes. Las operaciones CRUD están conectadas al Service y al Repository; la última ejecución completa recuperada de las pruebas tuvo una prueba de widget fallida.
- Pruebas: la última ejecución completa recuperada de `flutter test` terminó con 23 pruebas aprobadas y 1 fallida: `editar actualiza y eliminar confirma en la lista`, en `test/widget_test.dart`. Una nueva ejecución en esta preparación no produjo salida después de 90 segundos y se interrumpió. La última ejecución exitosa de `flutter analyze` registrada en el README informó cero problemas; la nueva ejecución tampoco produjo salida después de tres minutos y se interrumpió.
- Limitación conocida: JSONPlaceholder simula las respuestas de `POST`, `PATCH` y `DELETE`; no conserva las escrituras. La aplicación refleja el resultado en memoria, pero una recarga vuelve a los datos originales del servidor.

## 4. Archivos de evidencia

Las imágenes enlazadas están en `docs/capturas/`. La captura de error recuperable y su reintento queda pendiente de tomar en Edge y añadir a esa carpeta.

