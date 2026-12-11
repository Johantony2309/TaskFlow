# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/Johantony2309/TaskFlow
- APK: [Descargar TaskFlow.apk](../entrega/TaskFlow.apk).
- Problema que resuelve: TaskFlow permite organizar actividades académicas y consultar las tareas pendientes. Facilita el seguimiento de tareas mediante operaciones de creación, edición, eliminación y filtros.
- Usuario objetivo: estudiantes que necesitan organizar sus actividades académicas.
- Historial: el repositorio cuenta con más de 16 commits del curso.

## 2. Resultado de la aplicación

### Listado remoto de tareas
![Listado remoto de tareas](capturas/01-lista.png)
Se observa el listado obtenido desde la API, con títulos, prioridades y estados.

### Detalle de una tarea
![Detalle de una tarea](capturas/02-detalle.png)
Se visualiza el título, la descripción, la prioridad y el estado de una tarea.

### Formulario y validación
![Formulario y validación](capturas/03-formulario.png)
El formulario muestra la validación del título obligatorio cuando se intenta guardar vacío.

### Error recuperable
![Error recuperable y Reintentar](capturas/04-error.png)
Cuando no hay conexión a Internet, la aplicación muestra un mensaje y ofrece el botón Reintentar.

## 3. Cómo funciona
- Arquitectura: View -> ViewModel -> Repository -> TaskApiService -> API.
- Gestión de estado: Provider y ChangeNotifier.
- API: JSONPlaceholder, https://jsonplaceholder.typicode.com.
- Consulta: GET /todos?userId=1.
- Operaciones: creación, edición y eliminación mediante las funciones CRUD implementadas.
- Flujo comprobado: carga de lista, navegación al detalle, validación del formulario y recuperación de conexión.
- Pruebas: 31 pruebas automatizadas aprobadas; dart analyze lib test sin errores.
- Análisis Flutter: flutter analyze presentó un fallo interno del servidor de análisis durante las comprobaciones.
- Limitación: JSONPlaceholder simula operaciones de escritura; los cambios no se almacenan permanentemente en el servidor.

## 4. APK Android
- Compilación: flutter build apk --release.
- Resultado: app-release.apk, aproximadamente 51,2 MB.
- Dispositivo utilizado: TECNO LI7, Android 15 (API 35).
- La compilación se realizó en C:\FlutterBuild\TaskFlow para evitar problemas de caracteres especiales en la ruta original.
- La aplicación se probó en un TECNO LI7 con Android 15: listado remoto, detalle, validación del formulario, error de conexión y recuperación.
