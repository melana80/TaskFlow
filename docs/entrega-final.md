# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/melana80/TaskFlow.git
- APK: build/app/outputs/flutter-apk/app-release.apk (51.5 MB)
- Problema que resuelve: TaskFlow permite gestionar tareas personales consumiendo una API REST remota (JSONPlaceholder), con listado, detalle, creación, edición y eliminación de tareas, además de persistencia de configuración local.
- Usuario objetivo: Estudiantes o profesionales que necesitan una app sencilla de tareas con sincronización remota simulada.
- Historial: el repositorio muestra 20 commits del curso.

## 2. Resultado de la aplicación
![Listado remoto de tareas](capturas/01-lista.png)
![Detalle de una tarea](capturas/02-detalle.png)
![Formulario y validación](capturas/03-formulario.png)
![Error recuperable y Reintentar](capturas/04-error.png)

- Captura 1: Muestra la lista de tareas cargada desde la API remota JSONPlaceholder con indicador de carga inicial.
- Captura 2: Muestra el detalle de una tarea individual con su título, estado y acciones de editar/eliminar.
- Captura 3: Muestra el formulario de creación/edición con validación de campo título obligatorio y botón Guardar deshabilitado hasta completar.
- Captura 4: Muestra el mensaje de error recuperable al fallar la carga y el botón "Reintentar" que vuelve a consultar la API sin reiniciar la app.

## 3. Cómo funciona
- Arquitectura: View → ViewModel → Repository → TaskApiService → API.
- API y endpoint utilizado: https://jsonplaceholder.typicode.com/todos (GET, POST, PATCH, DELETE con userId=1).
- Flujo comprobado: listar tareas desde la API, ver detalle de una tarea, crear una nueva tarea con validación.
- Pruebas: flutter analyze → "No issues found"; flutter test → 27 tests pasan, 1 falla por desbordamiento de texto en prueba de accesibilidad (no afecta funcionalidad).
- Limitación conocida: JSONPlaceholder simula escrituras (POST/PATCH/DELETE devuelven 200/201 pero no persisten realmente los datos en el servidor).