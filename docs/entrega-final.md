# Presentación escrita de TaskFlow

## 1. Proyecto

- Repositorio de [TaskFlow](https://github.com/JosuePalma1/taskflow).
- APK para Android disponible en la [publicación de la entrega final](https://github.com/JosuePalma1/taskflow/releases/tag/entrega-final).
- TaskFlow reúne pendientes académicos para que el estudiante sepa qué le falta por hacer. Permite consultar detalles, buscar por título y actualizar el estado de las tareas.
- Está dirigida a estudiantes que organizan actividades y entregas durante la semana.
- El historial de la rama `main` contiene al menos 16 commits.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)

Al abrir TaskFlow, la lista muestra las tareas de la API con su estado y prioridad.

![Detalle de una tarea](capturas/02-detalle.png)

Al seleccionar una tarea, el detalle muestra su título, prioridad y estado, además de las acciones para editar, eliminar o cambiar su estado.

![Formulario y validación](capturas/03-formulario.png)

Al pulsar **Guardar** con los campos obligatorios vacíos, el formulario muestra los mensajes de validación.

![Error recuperable y botón Reintentar](capturas/04-error.png)

Al actualizar sin conexión, TaskFlow muestra el error y ofrece **Reintentar**. Al restablecer la conexión, esa acción vuelve a cargar la lista.

## 3. Cómo funciona

- Las pantallas usan `TasksViewModel` para gestionar la carga, los filtros y las operaciones. El ViewModel accede a `TaskRepository`, cuya implementación remota usa `TaskApiService` para consultar JSONPlaceholder.
- La API base es `https://jsonplaceholder.typicode.com`. Se usa `GET /todos?userId=2` para listar, `POST /todos` para crear, `PATCH /todos/{id}` para actualizar y `DELETE /todos/{id}` para eliminar. El detalle se abre con la tarea ya cargada.
- El APK release se instaló en un emulador Android 15. Se comprobó la carga de la lista, la apertura del detalle, el cambio de una tarea a completada, la validación del formulario y la recuperación con **Reintentar** al restablecer la conexión.
- `flutter analyze` terminó sin problemas y las 24 pruebas de `flutter test` pasaron.
- JSONPlaceholder simula las escrituras. TaskFlow refleja esos cambios en memoria y recupera los datos originales del servidor al recargar. La descripción, la prioridad y la fecha límite son campos locales.
