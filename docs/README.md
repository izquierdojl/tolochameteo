# Documentación técnica

Este directorio reúne la documentación para quien quiera entender, compilar,
desplegar o contribuir a TolochaMeteo. La presentación del producto y las capturas
están en el [README principal](../README.md).

| Documento | Para qué sirve |
|---|---|
| [Arquitectura](arquitectura.md) | Stack, capas, estructura y decisiones técnicas. |
| [Desarrollo](desarrollo.md) | Entorno, comandos, tests, builds y problemas habituales. |
| [OpenSpec](openspec.md) | Cómo se proponen, aplican, archivan y publican los cambios. |
| [CI/CD](ci-cd.md) | Workflows de GitHub Actions, artefactos y publicación. |
| [Servidor central](servidor-central.md) | Proxy privado de AEMET, Docker, VPS y Apache. |
| [Datos y fuentes](datos.md) | AEMET, catálogos, mapas, caché, unidades y atribuciones. |
| [Capturas](capturas/) | Imágenes de ejemplo usadas en el README. |

## Referencias del repositorio

- [AGENTS.md](../AGENTS.md): constitución del proyecto y reglas que prevalecen.
- [openspec/config.yaml](../openspec/config.yaml): configuración de OpenSpec.
- [deploy/VPS.md](../deploy/VPS.md): despliegue del servidor central.
- [packaging/README.md](../packaging/README.md): paquetes de escritorio.

Las capturas están tomadas en un móvil Android con datos reales de AEMET y el tema
claro. No muestran claves, tokens ni datos privados.
