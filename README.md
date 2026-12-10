## TaskFlow

**Problema:** organizar actividades académicas y saber qué entregas semanales siguen pendientes.

**Usuario objetivo:** estudiante que planifica y revisa sus tareas durante la semana.

## Requisitos

- Flutter SDK disponible en `PATH`. El proyecto declara Dart `^3.13.7` en `pubspec.yaml`. Para instalar Flutter, sigue la [guía oficial](https://docs.flutter.dev/install).
- Android SDK instalado con Android Studio. Consulta la [configuración oficial de Android para Flutter](https://docs.flutter.dev/platform-integration/android/setup). El proyecto usa el `compileSdk` y NDK indicados por el Flutter SDK instalado.
- JDK 17, indicado en `android/app/build.gradle.kts`.
- Un emulador Android o un teléfono conectado por USB. Para usar un teléfono, habilita Developer options y USB debugging y autoriza el equipo cuando lo solicite. Los pasos pueden variar por fabricante; consulta la guía de [depuración en el dispositivo](https://developer.android.com/studio/debug/dev-options).
- Microsoft Edge instalado si vas a tomar las capturas web; `flutter devices` debe mostrar el destino `edge`.
- Conexión a internet para consultar JSONPlaceholder.

## Instalación

1. Instala Flutter y Android Studio siguiendo las guías enlazadas en **Requisitos**.
2. En Android Studio, abre **More Actions > Virtual Device Manager** desde la pantalla de bienvenida, o **View > Tool Windows > Device Manager** si ya abriste un proyecto. Selecciona **Create Device**, elige un modelo y una imagen de Android, termina la configuración e inicia el emulador. Para un teléfono, conéctalo y acepta la autorización de depuración USB.
3. En una terminal, revisa la instalación y acepta las licencias de Android:

   ```shell
   flutter doctor -v
   flutter doctor --android-licenses
   flutter doctor
   ```

   Resuelve los avisos del apartado Android toolchain antes de continuar.
4. Abre una terminal en la raíz del proyecto (`taskflow`) y comprueba que Flutter detecte el emulador o teléfono:

   ```shell
   flutter devices
   ```

5. Instala las dependencias y ejecuta la aplicación:

   ```shell
   flutter pub get
   flutter run
   ```

   Si hay varios dispositivos, reemplaza `<device-id>` por el identificador Android que muestra `flutter devices`:

   ```shell
   flutter run -d <device-id>
   ```

## Arquitectura

El flujo de tareas es:

```text
Vista → TasksViewModel → TaskRepository → RemoteTaskRepository → TaskApiService → JSONPlaceholder
```

- `lib/main.dart` es el punto de entrada. Selecciona `RemoteTaskRepository`, lo provee a `TasksViewModel` y dispara la carga inicial.
- `lib/app/taskflow_app.dart` configura MaterialApp y GoRouter. Las rutas son `/` (lista), `/new` (formulario), `/task/:id` (detalle) y `/settings` (preferencias).
- `lib/features/tasks/presentation/` contiene `task_list_screen.dart`, `task_detail_screen.dart`, `task_form_screen.dart`, `task_search_controls.dart` y `tasks_view_model.dart`.
- `lib/features/tasks/domain/task.dart` define el modelo `Task` y su conversión JSON.
- `lib/features/tasks/data/task_repository.dart` declara el contrato; `remote_task_repository.dart` implementa el acceso remoto y `task_api_service.dart` contiene las solicitudes Dio.
- `local_task_repository.dart` contiene cinco tareas de ejemplo. `main.dart` no lo selecciona; los tests usan repositorios locales o falsos según el flujo.
- `lib/core/` contiene el tema, los mensajes de error y la pantalla y almacenamiento de preferencias.

El detalle toma la tarea ya cargada en `TasksViewModel`; abrir `/task/:id` no solicita una tarea individual a la API.

## API y limitaciones

La URL base es `https://jsonplaceholder.typicode.com`. `TaskApiService` fija `userId = 2`; este valor no se selecciona desde la app.

| Operación | Endpoint | Datos enviados |
| --- | --- | --- |
| Listar tareas | `GET /todos?userId=2` | `userId` como parámetro de consulta |
| Crear | `POST /todos` | `title`, `completed`, `userId` |
| Editar | `PATCH /todos/{id}` | `title`, `completed` |
| Eliminar | `DELETE /todos/{id}` | Ninguno |

El JSON remoto contiene `id` (entero), `title` (texto), `completed` (booleano) y `userId` (entero). `Task.fromJson` adapta `completed` a `isCompleted`. El modelo local también tiene `description` y `priority`, pero la API no envía esos campos; sus valores se conservan solo en memoria. La fecha opcional del formulario está en `TaskDraft`, pero todavía no forma parte de `Task` ni se guarda.

JSONPlaceholder simula las respuestas de `POST`, `PATCH` y `DELETE`: no persiste esos cambios. TaskFlow refleja una operación exitosa en la lista en memoria, pero al volver a cargar, la API devuelve sus datos originales. Marcar una tarea como completada también cambia solo el estado local. El contrato conceptual `/tasks` que aparece abajo no es la ruta usada por el servicio actual.

## Pruebas

Desde la raíz del proyecto:

```shell
flutter analyze
flutter test
```

La suite está en `test/`: `task_api_service_test.dart` verifica solicitudes y errores HTTP; `tasks_view_model_test.dart` cubre estado y filtros; `widget_test.dart` cubre navegación y CRUD; `settings_screen_test.dart` verifica las preferencias. `task_model_test.dart` y `task_widgets_test.dart` prueban el modelo y widgets aislados.

## Capturas

Las capturas disponibles en `docs/screenshots/` son:

- Lista: [task-list.png](docs/screenshots/task-list.png).
- Estado vacío: [task-empty.png](docs/screenshots/task-empty.png).

Siguen pendientes las capturas de detalle, formulario, errores y recuperación. En Windows, comprueba que `flutter devices` muestre `edge`; desde la raíz del proyecto ejecuta `flutter run -d edge`. Guarda las imágenes en `docs/screenshots/` con estos nombres:

- Detalle: `task-detail.png`. En la lista, abre una tarea y captura la pantalla.
- Formulario: `task-form.png`. Vuelve a la lista, pulsa **Nueva tarea** y captura el formulario sin guardarlo.
- Error sin conexión: `task-error-offline.png`. En Edge, abre DevTools con `F12`, selecciona **Network**, abre el menú **No throttling** y elige **Presets > Offline**. Vuelve a la app y pulsa **Actualizar**.
- Recuperación de conexión: `task-recovered-offline.png`. En el mismo menú selecciona **No throttling** para restaurar la conexión, pulsa **Reintentar** y captura la lista. Consulta la guía de Microsoft sobre [simular una conexión sin red en Edge DevTools](https://learn.microsoft.com/en-us/microsoft-edge/devtools-guide-chromium/network/reference).
- Error HTTP 404: `task-error-http.png`. En `lib/features/tasks/data/task_api_service.dart`, cambia temporalmente el path GET `'/todos'` por `'/ruta-inexistente'`. En la terminal de `flutter run`, pulsa `r` para Hot Reload; pulsa **Actualizar** y captura el error.
- Recuperación HTTP: `task-recovered-http.png`. Restaura `'/todos'`, pulsa `r` para Hot Reload sin cerrar la app y después pulsa **Reintentar**. Captura la lista recuperada.

Al terminar, deja restaurados `/todos` y `userId = 2`. Hot Reload con `r` conserva la pantalla de error para poder probar **Reintentar**; no reinicies la app durante esos pasos.

## Alcance de TaskFlow

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer. Criterio: la lista muestra título, prioridad y estado.
2. Como estudiante, quiero abrir una tarea para leer su descripción. Criterio: al tocar una tarjeta aparece el detalle de esa tarea.
3. Como estudiante, quiero crear una tarea para registrar un pendiente. Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir su título. Criterio: el cambio guardado aparece en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista. Criterio: después de confirmar, desaparece de la lista.

### Modelo de datos

`Task`: `id` (entero único), `title` (texto), `description` (texto), `priority` (Alta, Media o Baja), `isCompleted` (booleano) y `userId` (entero del usuario de prueba).

### Pantallas y requisitos

- Lista: tarjetas de tareas y acción para crear.
- Detalle: información completa con acciones para editar el título y eliminar.
- Formulario: título, descripción, prioridad y fecha límite opcional.
- La navegación usa textos comprensibles; un id inexistente muestra un mensaje en vez de cerrar la app.

### Contrato de API del dominio

Este es el contrato previsto para un backend propio; el servicio actual lo adapta a JSONPlaceholder:

```text
GET    /tasks        listar tareas
GET    /tasks/:id    consultar detalle
POST   /tasks        crear tarea
PATCH  /tasks/:id    actualizar tarea
DELETE /tasks/:id    eliminar tarea
```

### Lista de verificación

- [ ] Confirmar en Edge que la app inicia, consulta la API real y muestra la lista. El test del servicio valida `GET /todos?userId=2` con un adaptador simulado.
- [x] Lista y detalle muestran la tarea seleccionada; hay pruebas de widgets para ambos.
- [x] Formulario valida los campos y Cancelar vuelve sin crear ni mostrar éxito.
- [ ] Crear, editar y eliminar actualizan la lista y muestran un mensaje de éxito o error; la última prueba de edición/eliminación falló y falta confirmarlo.
- [x] Reintentar recupera una carga fallida; la prueba simula el fallo y la respuesta posterior.
- [x] Búsqueda, filtro de pendientes y preferencias funcionan; las pruebas cubren filtros y lectura/guardado del nombre.
- [ ] `flutter analyze`: pendiente de repetir; el intento del 10 de diciembre de 2026 no terminó en el entorno de revisión.
- [ ] `flutter test`: la última ejecución completa recuperada tuvo 23 pruebas aprobadas y 1 fallida (`editar actualiza y eliminar confirma en la lista`); el intento del 10 de diciembre de 2026 no terminó.
- [ ] Evidencia manual en Edge: capturas de los errores de conexión y HTTP y de ambas recuperaciones.
