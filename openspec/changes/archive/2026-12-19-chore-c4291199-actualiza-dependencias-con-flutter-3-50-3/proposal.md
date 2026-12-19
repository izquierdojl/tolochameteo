## Why

Tras actualizar el SDK a Flutter 3.50.3, `flutter pub upgrade` no mueve ningún paquete: `flutter_launcher_icons ^0.14.4` exige `cli_util ^0.4` y bloquea `flutter_svg` 2.6.0, `vector_graphics_compiler` 1.3.9 y `jni_util` 1.0.1.

## What Changes

- Se elimina `flutter_launcher_icons` de `dev_dependencies`; la configuración `flutter_launcher_icons:` del `pubspec.yaml` se conserva para regenerar iconos con `dart pub global activate flutter_launcher_icons`.
- Se actualizan las dependencias resolubles con `flutter pub upgrade`.
- `xml` sigue en 7.0.1 porque `vector_graphics_compiler` exige `xml` <= 7.0.1.

## Impact

- Sin cambios de comportamiento ni de capacidades: no hay deltas de specs.
- `pubspec.yaml` y `pubspec.lock`.
