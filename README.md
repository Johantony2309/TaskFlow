# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://flutter.dev/docs/resources)

For help getting started with Flutter development, view the
[online documentation](https://flutter.dev/docs), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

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
Detalle: información completa y futuras acciones de editar o eliminar.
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

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

### Alcance de esta entrega
Sesión 5: cinco tareas locales personalizadas, lista `/`, detalle `/task/:id`,
conversión JSON y navegación de regreso. Se conserva el panel de objetivo diario
anterior. Crear, editar y eliminar son requisitos futuros; no se implementan
API real, autenticación ni arquitectura MVVM en esta sesión.

Las tareas de Johantony son planificar la semana, revisar la legibilidad,
completar el panel diario (completada), validar las tarjetas y preparar la entrega.
Sus identificadores son 1–5 y pertenecen al usuario de prueba 1.

### Bocetos de las tres pantallas
```text
Lista actual            Detalle actual          Formulario futuro
Mis tareas              Título                  Nueva / Editar tarea
○ Título · prioridad >  Descripción             [Título]
✓ Título · prioridad >  Prioridad y estado      [Descripción]
                        ID y usuario            [Prioridad]
[Crear: futuro]          [Volver al listado]     [Guardar] [Cancelar]
```

### Ejemplo del contrato JSON
```json
{
  "id": 7,
  "title": "Preparar exposición",
  "description": "Organizar diapositivas y practicar",
  "priority": "Alta",
  "isCompleted": false,
  "userId": 1
}
```
`Task.fromJson` convierte un mapa con estos seis campos y tipos en una tarea.
El contrato futuro usará objetos así para detalle y una lista de objetos para
GET /tasks; POST recibirá los datos editables y devolverá la tarea con id;
PATCH recibirá los campos cambiados; DELETE confirmará la eliminación.
No existe un servidor conectado todavía.

### Calidad y ejecución
Usabilidad: estados con iconos y texto en detalle; navegación comprensible.
Mantenibilidad: una única clase Task en lib/task.dart, separada de los widgets.
Rendimiento: ListView.builder construye los elementos según se necesitan.
Robustez: identificadores inválidos o inexistentes muestran un mensaje.

```sh
flutter pub get
flutter run
dart format lib
flutter analyze
flutter test
```
La prueba verifica las cinco rutas de detalle, el retorno, ids únicos, estados,
usuario de prueba, conversión JSON y rutas inválidas.

## API de tareas — sesión 7

TaskFlow consulta JSONPlaceholder, una API REST pública con datos de prueba:
<https://jsonplaceholder.typicode.com/todos?userId=1>.
El método es GET y el filtro activo `userId=1` limita las tareas al usuario 1.
La respuesta HTTP 200 contiene una lista de objetos con `userId`, `id`, `title`
y `completed`; este último se convierte en `Task.isCompleted`.

```json
{
  "userId": 1,
  "id": 1,
  "title": "delectus aut autem",
  "completed": false
}
```

La API no proporciona descripción ni prioridad. El modelo añade los valores
explícitos de ejemplo `Sin descripción (API)` y `Sin prioridad (API)`.
`fromJson` también conserva la compatibilidad con los seis campos locales:
si existe `isCompleted`, se usa antes que `completed`.

`TaskApiService` conoce la URL HTTPS, el filtro, Dio y los tiempos de espera;
Dio decodifica JSON y `Task.fromJson` convierte cada mapa a un modelo tipado.
`RemoteTaskRepository` obtiene las tareas del Service y conserva una copia en
memoria. `TasksViewModel.loadTasks` espera el Future, gestiona la señal básica de
carga o error y llama a `notifyListeners`; Provider reconstruye lista y detalle.
Las vistas no conocen la URL ni realizan peticiones HTTP.

Marcar una tarea modifica únicamente la copia en memoria, sin POST ni PATCH.
`toggleCompleted` guarda y actualiza el estado visible sin repetir GET.
Al reiniciar o volver a cargar desde la API se recupera el estado remoto.
Las cinco tareas personalizadas siguen intactas en `LocalTaskRepository`, cuyo
`getTasks` ahora devuelve `Future<List<Task>>`. La fuente activa al finalizar es
`RemoteTaskRepository(TaskApiService())`; no hay persistencia ni CRUD remoto.

El usuario elegido para esta entrega es 1. Se comprobó temporalmente userId=2 con HTTP 200 y 20 tareas
(primera tarea id 21); se restauró userId=1 antes de publicar.
La configuración de la sesión 7 sustituye la fuente local activa descrita en
las sesiones anteriores. Para ejecutar y comprobar:

```sh
flutter pub get
flutter run
dart format lib
flutter analyze
flutter test
flutter build web --no-tree-shake-icons --no-wasm-dry-run
```

## Sesión 13: Preferencias de usuario

Se añade una pantalla de configuración (`/settings`) donde el usuario puede
establecer su nombre. El nombre se guarda localmente en el dispositivo mediante
`shared_preferences` (clave `user_name`). **No es una sesión autenticada**: no
hay inicio de sesión, tokens ni backend de usuarios. El nombre es solo una
preferencia local para personalizar la interfaz; se muestra como valor por
defecto "Estudiante" y persiste entre reinicios completos de la aplicación (no
hot reload).

### Cambios principales
- Dependencia `shared_preferences` (versión async).
- `UserPreferences` en `lib/core/user_preferences.dart` encapsula la lectura/escritura.
- `SettingsScreen` en `lib/core/settings_screen.dart` con carga asíncrona, campo de texto,
  botón Guardar, `SnackBar` de confirmación y comprobaciones de `mounted`.
- Ruta `/settings` registrada en `appRouter`.
- Botón "Configuración" (icono `settings`) en el `AppBar` de la lista, junto a "Actualizar".
- Proveedor `UserPreferences` añadido en `TaskFlowApp` (MultiProvider).

### Verificación manual
1. Abrir la app, ir a Configuración, cambiar el nombre a "Juan", pulsar Guardar.
2. Cerrar la app completamente (no hot reload, sino matar el proceso).
3. Volver a abrir la app, ir a Configuración: el campo debe mostrar "Juan".

### Pruebas
Se mantienen las 18 pruebas de la sesión 12. Se añaden pruebas para
`UserPreferences` (lectura/escritura) y para la navegación a `/settings`.

### Comandos de calidad
```sh
flutter pub get
flutter run
dart format lib test
flutter analyze
flutter test
```

## Sesión 14: Búsqueda y filtrado de tareas

Se añade funcionalidad de búsqueda y filtrado en la lista de tareas.

### Nuevas características
- **Búsqueda por título**: campo de texto que filtra las tareas en tiempo real sin distinguir mayúsculas/minúsculas y aplicando `trim()`.
- **Filtro "Solo pendientes"**: interruptor (switch) que muestra únicamente las tareas no completadas.
- **Botón "Limpiar filtros"**: restablece tanto la búsqueda como el filtro de pendientes.
- **Mensaje de cero resultados**: cuando la combinación de filtros no coincide con ninguna tarea, se muestra "No hay resultados para estos filtros.".
- **Accesibilidad**: tooltips descriptivos en todos los controles, iconos identificativos, y soporte para texto grande sin desbordamiento.

### Cambios principales
- `TasksViewModel` añade:
  - `String query` y `bool onlyPending` para el estado de los filtros.
  - Getter `visibleTasks` que devuelve la lista filtrada sin modificar `_tasks` original.
  - Métodos `setQuery(String)`, `setOnlyPending(bool)`, `clearFilters()` con `notifyListeners()`.
- Nuevo widget `TaskSearchControls` (`lib/features/tasks/presentation/task_search_controls.dart`):
  - `StatefulWidget` con `TextEditingController` y `dispose()`.
  - Campo "Buscar por título" con icono de limpieza interno.
  - `SwitchListTile` "Solo pendientes" con icono secundario.
  - Botón "Limpiar filtros" deshabilitado cuando no hay filtros activos.
- `TaskListScreen` integra los controles usando `CustomScrollView` con `SliverToBoxAdapter` y `SliverList` para evitar overflow y mantener `RefreshIndicator`.
- Se conservan todas las ramas de estado: carga, error, lista vacía remota, y lista con resultados.

### Cómo usar los filtros
1. Escriba en el campo "Buscar por título" para filtrar tareas que contengan ese texto (insensible a mayúsculas).
2. Active "Solo pendientes" para ocultar tareas completadas.
3. Ambos filtros se combinan (AND lógico).
4. Pulse "Limpiar filtros" para restablecer la vista completa.
5. Los filtros persisten mientras no se limpien ni se recargue la lista desde la API.

### Pruebas añadidas (sesión 14)
- Búsqueda sin distinguir mayúsculas/minúsculas.
- Filtro de tareas pendientes.
- Combinación de búsqueda y filtro.
- Cero coincidencias muestra mensaje adecuado.
- Restauración de la lista completa con `clearFilters()`.
- Verificación de que los datos originales del repositorio no se modifican.

### Comandos de calidad actualizados
```sh
flutter pub get
flutter run
dart format lib test
flutter analyze
flutter test
flutter build web --no-tree-shake-icons --no-wasm-dry-run
```

---

## Sesión 15: Documentación y preparación de entrega

### Objetivo
TaskFlow es una aplicación Flutter para organizar tareas académicas, consultar pendientes y gestionar actividades.

### Requisitos
- Flutter SDK y Dart.
- Visual Studio Code o Android Studio.
- Android SDK y emulador o dispositivo físico para Android.
- Navegador compatible con Flutter Web.
- Conexión a Internet para consultar JSONPlaceholder.

### Instalación
```sh
git clone https://github.com/Johantony2309/TaskFlow.git
cd TaskFlow
flutter pub get
flutter run
```

Para ejecutar en Chrome:
```sh
flutter run -d chrome
```

### Arquitectura
La aplicación utiliza MVVM y Provider:

Vista -> ViewModel -> Repository -> TaskApiService -> API

- lib/main.dart: entrada de la aplicación.
- lib/app/taskflow_app.dart: configuración de la aplicación y navegación.
- lib/core/: tema, manejo de errores y preferencias.
- lib/features/tasks/domain/task.dart: modelo Task.
- lib/features/tasks/data/: repositorios y servicio HTTP.
- lib/features/tasks/presentation/: pantallas, controles y ViewModel.
- test/: pruebas automatizadas.

### Funcionalidades
- Consultar la lista y el detalle de tareas.
- Crear, editar y eliminar tareas.
- Mostrar errores y permitir reintentar la carga.
- Buscar por título y filtrar tareas pendientes.
- Limpiar los filtros.
- Guardar localmente el nombre mostrado del usuario.

### API y limitaciones
TaskFlow consulta JSONPlaceholder:

https://jsonplaceholder.typicode.com/todos?userId=1

Los datos remotos incluyen userId, id, title y completed.
JSONPlaceholder es una API de pruebas y no garantiza persistencia real de las operaciones de escritura.
La aplicación no dispone de autenticación real de usuarios.

### Verificación
```sh
flutter pub get
dart format lib test
flutter analyze
flutter test
```

Como comprobación adicional del código:
```sh
dart analyze lib test
```

En esta revisión se aprobaron 31 pruebas y dart analyze lib test no encontró problemas.
flutter analyze presentó un fallo del servidor de análisis, por lo que no se considera aprobado ese comando.

### Evidencias para la entrega
Incluir capturas de la lista, el detalle, el formulario, los errores, los filtros y las preferencias.
Las secciones anteriores del README se conservan como documentación histórica del desarrollo.
