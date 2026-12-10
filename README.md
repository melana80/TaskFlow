# Documentación de TaskFlow

## TaskFlow

TaskFlow es una aplicación Flutter para organizar tareas académicas por
prioridad y consultar su avance. Resuelve la necesidad de reunir pendientes,
priorizarlos y revisar su estado desde una sola lista.

### Usuario objetivo

Melani, estudiante universitaria que necesita reunir sus pendientes de clase y
proyecto en una lista, priorizarlos y revisar el detalle de cada actividad.
La lista se carga desde `GET /todos?userId=1` de JSONPlaceholder. Para los 20
identificadores de ese usuario, la aplicación presenta títulos, descripciones y
prioridades en español; conserva del servicio remoto el identificador, el
usuario y el estado.

## Historias de usuario

1. **Consultar pendientes:** Como estudiante, quiero ver mis tareas para saber
   qué actividades tengo que completar. **Criterio:** la lista presenta las
   tareas con título y prioridad.
2. **Revisar una tarea:** Como estudiante, quiero abrir una tarea para conocer
   sus datos completos. **Criterio:** al tocar una tarjeta se muestra el título,
   la descripción, la prioridad, el estado y el usuario de esa tarea.
3. **Crear una tarea:** Como estudiante, quiero registrar un pendiente nuevo.
   **Criterio:** el formulario no permite guardar si el título está vacío
   y agrega a la lista una tarea válida.
4. **Actualizar una tarea:** Como estudiante, quiero corregir los datos de una
   actividad. **Criterio:** al guardar cambios, el título nuevo se refleja en
   la lista y el detalle.
5. **Eliminar una tarea:** Como estudiante, quiero quitar actividades que ya no
   necesito. **Criterio:** después de confirmar la eliminación, la tarea ya no
   aparece en la lista y su ruta muestra que no fue encontrada.

## Requisitos

### Funcionales

- Mostrar las tareas del usuario identificado por `userId`.
- Permitir navegar de la lista al detalle usando el `id` de la tarea.
- Mostrar un mensaje comprensible cuando el `id` solicitado no existe.
- En el formulario, exigir un título y permitir descripción y prioridad.
- Permitir editar y eliminar tareas.

### No funcionales

- Usar textos en español y controles accesibles y comprensibles.
- Mantener los identificadores de tarea únicos y no mostrar datos de otro
  usuario.
- Mantener la navegación estable ante un identificador mal formado o
  inexistente.

### Requisitos de desarrollo

- Flutter SDK con Dart `^3.13.7` (verificado con Flutter 3.47.8 y Dart 3.13.7).
- Android SDK configurado y licencias aceptadas para ejecutar en Android.
- Emulador Android o teléfono conectado; `flutter devices` muestra los destinos
  disponibles.

## Modelo de datos

`Task` contiene los siguientes campos:

| Campo | Tipo JSON | Requisito |
|---|---|---|
| `id` | entero | Identificador único de la tarea |
| `title` | cadena | Título; obligatorio al crear |
| `description` | cadena | Descripción de la actividad |
| `priority` | cadena | `Alta`, `Media` o `Baja` |
| `isCompleted` | booleano | Estado de finalización |
| `userId` | entero | Identificador del usuario propietario |

Ejemplo de representación JSON:

```json
{
  "id": 1,
  "title": "Terminar el avance de TaskFlow",
  "description": "Integrar el modelo y verificar la lista de tareas",
  "priority": "Alta",
  "isCompleted": false,
  "userId": 1
}
```

## Pantallas

1. **Lista:** muestra las tareas del usuario con título y prioridad; cada
   tarjeta abre su detalle. Permite buscar por título y mostrar solo pendientes.
2. **Detalle:** muestra los campos de una tarea y ofrece volver a la lista.
3. **Configuración:** permite guardar el nombre mostrado por la aplicación
   localmente; al abrir la pantalla, se carga el último nombre guardado o
   `Estudiante` si todavía no existe uno.
4. **Formulario:** permite crear una tarea con título, descripción y prioridad;
   el identificador y el usuario los asigna la API y el estado inicial es
   pendiente.

## Instalación

Desde la raíz del proyecto:

```bash
flutter pub get
flutter run
```

`flutter run` inicia en el dispositivo disponible. Para elegir Chrome u otro
destino explícitamente, consulta `flutter devices` y usa `flutter run -d <id>`.

## Arquitectura

La presentación consume el ViewModel; el ViewModel trabaja contra el contrato
del repositorio y el repositorio remoto delega HTTP al servicio:

```text
TaskListScreen / TaskDetailScreen / TaskFormScreen
                 → TasksViewModel
                 → TaskRepository
                 → RemoteTaskRepository
                 → TaskApiService (Dio)
                 → JSONPlaceholder
```

`provider` comparte `TasksViewModel` y `go_router` gestiona las rutas.
`LocalTaskRepository` se conserva para pruebas con datos controlados.

## API y limitaciones

La URL base es `https://jsonplaceholder.typicode.com`. La aplicación consulta
JSONPlaceholder y adapta las tareas a la interfaz en español.

| Método y ruta | Uso | Cuerpo enviado |
|---|---|---|---|
| `GET /todos?userId=1` | Listar tareas del usuario | Sin cuerpo |
| `POST /todos` | Crear tarea (simulado) | `title`, `completed`, `userId` |
| `PATCH /todos/{id}` | Actualizar título o estado (simulado) | `title`, `completed` |
| `DELETE /todos/{id}` | Eliminar tarea (simulado) | Sin cuerpo |

JSONPlaceholder usa este esquema para cada tarea:

```json
{
  "userId": 1,
  "id": 1,
  "title": "delectus aut autem",
  "completed": false
}
```

La aplicación convierte `completed` a `isCompleted` y completa el modelo
interno `Task` con `description` y `priority`; para los IDs 1–20 localiza esos
textos en español. Las escrituras `POST`, `PATCH` y `DELETE` son simuladas:
JSONPlaceholder responde a las solicitudes, pero no conserva los cambios. La
app los refleja en memoria hasta volver a cargar la lista, cuando consulta los
datos originales. La fecha opcional del formulario todavía no forma parte del
modelo ni se envía a la API.

## Pruebas

Las pruebas de widgets reproducen los estados sin depender de la disponibilidad
del servicio. `test/task_list_states_test.dart` usa un repositorio controlado:

- **Carga:** mantiene pendiente la respuesta de prueba y comprueba el indicador
  sin añadir demoras artificiales al código de producción.
- **Lista:** el repositorio de prueba devuelve tres tareas.
- **Detalle:** selecciona una tarea con datos remotos y verifica que el título
  y la ruta conservan su id.
- **Vacío:** devuelve una lista vacía.
- **Error:** falla la primera carga con una excepción simulada. La prueba
  comprueba el mensaje y pulsa **Reintentar**; la segunda llamada devuelve las
  tareas. Comprueba que la lista aparece y que la misma aplicación sigue
  montada, sin reiniciarla.
- **Escala de texto:** simula Android con escala 2.0 y comprueba la visibilidad
  de títulos, mensajes y acciones.

`test/remote_task_repository_test.dart` comprueba las solicitudes GET, POST,
PATCH y DELETE con respuestas simuladas; no modifica el servicio real.

La pantalla de configuración se abre desde el botón de engranaje en la lista.
El nombre es una preferencia local del dispositivo, guardada con
`shared_preferences`; no representa una sesión autenticada ni identifica a un
usuario en un servidor.

```bash
flutter analyze
flutter test
```

Para formatear el código Dart antes de validar:

```bash
dart format lib
```

## Capturas

Capturas disponibles en `evidencias/`:

### Lista

![Lista de tareas](./evidencias/file25.jpe)

### Detalle

![Detalle de tarea](./evidencias/files5.jpe)

### Formulario

Captura pendiente; el formulario está implementado en
[task_form_screen.dart](./lib/features/tasks/presentation/task_form_screen.dart),
pero no hay una imagen suya entre las capturas disponibles.

### Manejo de errores

![Error de conexión y acción para reintentar](./evidencias/file26.jpe)

## Lista de verificación

- [x] Inicio: la app carga tareas desde JSONPlaceholder.
- [x] Lista: muestra tareas y permite filtrarlas por título y estado.
- [x] Detalle: presenta la tarea seleccionada y su estado.
- [x] Formulario: valida el título y crea tareas.
- [x] CRUD: crear, editar y eliminar muestran resultado o error.
- [x] Error: reintentar recupera una carga fallida.
- [x] Búsqueda: el texto y el filtro de pendientes se aplican y se limpian.
- [x] Configuración: carga y guarda el nombre local.
- [x] `flutter analyze` y `flutter test` terminan bien.
- [ ] Persistencia de cambios en el servidor: pendiente; JSONPlaceholder no
  conserva las escrituras simuladas.
