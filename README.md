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

### Pantallas previstas
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa con acciones para editar el título y eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

Este contrato expresa las operaciones del dominio. La implementación actual las conecta con las rutas /todos de JSONPlaceholder.

### API de tareas

TaskFlow consulta `GET https://jsonplaceholder.typicode.com/todos?userId=2` mediante HTTPS y Dio. El par?metro `userId` filtra las tareas del usuario seleccionado; actualmente se usa **2**, configurado en `TaskApiService`.

La respuesta contiene `userId`, `id`, `title` y `completed`. `Task.fromJson` transforma `completed` en `isCompleted` y completa los campos ausentes con `Sin descripci?n (API)` y `Sin prioridad (API)`.

El servicio obtiene y convierte los datos de forma as?ncrona; el repositorio los entrega al ViewModel, que actualiza las pantallas. Marcar una tarea como completada o pendiente solo cambia el estado local en memoria: no se env?a a la API y se pierde al volver a cargar las tareas.

### Escrituras de prueba

Para crear, TaskFlow envía `POST /todos` con `title`, `completed` y `userId`.
Para editar el título, envía `PATCH /todos/:id` con `title` y `completed`. Para eliminar, usa `DELETE /todos/:id`.
La descripción y la prioridad se conservan en el modelo local porque la API de práctica no incluye esos campos.

**JSONPlaceholder simula las escrituras:** responde a POST, PATCH y DELETE, pero no persiste los cambios en su colección. La app refleja cada operación en la lista en memoria después de recibir una respuesta exitosa; al recargar, GET vuelve a entregar los datos originales. Por eso, las capturas de antes y después muestran el resultado durante la sesión, no una escritura permanente en el servidor.

### Estados de carga y evidencia

La pantalla de tareas muestra un indicador mientras espera la respuesta, la lista cuando la API devuelve tareas, un mensaje para una lista vacia y un mensaje de error con la accion **Reintentar** si falla la solicitud. En el estado vacio se puede volver a consultar con **Actualizar**. La lista tambien permite actualizar deslizando hacia abajo o con el boton de recarga.

Para reproducir los estados con la API:

1. **Lista (exito):** dejé `userId` en `2` en `TaskApiService` y abrí la app con conexion a internet.
2. **Vacio:** cambié temporalmente `userId` a `9999` y vuelví a cargar la app; la API de ejemplo no tiene tareas para ese usuario y mostró el mensaje de vacío.
3. **Error y reintento:** desconecté el internet y vuelví a cargar para ver el error. Sin cerrar la app, restauré  la conexion y toqué el botoón  **Reintentar**; la lista apareció..

Las capturas de referencia se guardan en `docs/screenshots/`. La lista muestra la respuesta remota; las pantallas vacia y de error se provocan siguiendo los pasos anteriores.

- Lista: [docs/screenshots/task-list.png](docs/screenshots/task-list.png)
- Vacio: [docs/screenshots/task-empty.png](docs/screenshots/task-empty.png)
- Error: [docs/screenshots/task-error.png](docs/screenshots/task-error.png)

Ejecuta `flutter test test/widget_test.dart` para validar carga, lista, vacio, detalle y reintento. La prueba de reintento provoca un fallo y recupera la lista pulsando **Reintentar** dentro de la misma app. Para volver a tomar las capturas, ejecuta la app con `flutter run -d chrome` y usa las instrucciones anteriores para reproducir cada estado.
