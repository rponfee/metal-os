# Reglas del proyecto

Distro para jugar basada en Arch Linux. El nombre, los colores y las direcciones están en `brand.env`.
El plan de trabajo es `PROMPTS.md`, que está solo en la PC de desarrollo. Se hace un prompt por conversación.

## Reglas que se cumplen siempre

1. Nunca escribas en discos reales (`/dev/sd*`, `/dev/nvme*`) ni uses `dd`. Todo se prueba en imágenes qcow2.
2. No toques la partición EFI, el arranque ni el `pacman.conf` de la PC de desarrollo.
3. Antes de usar `sudo`, explicá qué va a hacer y esperá el OK.
4. No uses repos, paquetes binarios ni marca de CachyOS. Su código GPL se puede leer y compilar, citando el origen.
5. Nada del AUR sin mostrar el PKGBUILD revisado y fijado a un commit.
6. Nunca leas, copies ni pidas llaves privadas GPG. Se trabaja solo con el fingerprint.
7. Cada cambio trae una prueba que falle si eso se rompe. No digas que anda si no la corriste.
8. Antes de escribir comandos de archiso, pacman, Calamares o Limine, leé su documentación actual. No te fíes de tu memoria.
9. Al terminar: commit chico y un resumen de qué cambiaste, cómo lo probaste y qué quedó sin probar.

## El nombre

- El nombre visible vive solo en `brand.env` (`NAME` y `NAME_SHORT`). En otro archivo, `tools/check.sh` lo marca como error.
- Los scripts lo leen con `cargar_marca`, de `tools/lib/marca.sh`. Los archivos de la web usan `@NAME@`, `@HOME_URL@` y las demás claves entre arrobas.
- `metal`, en minúscula, es el prefijo técnico de paquetes y carpetas. Es fijo y no sigue al nombre.

## Carpetas

| Carpeta | Qué va |
|---|---|
| `iso/` | Perfil de archiso |
| `packages/` | Una carpeta con su PKGBUILD por paquete |
| `tests/repo/` | Pruebas de las herramientas de este repo |
| `tests/vm/`, `tests/update/`, `tests/hw/` | Pruebas en máquina virtual, de actualizaciones y en PC reales |
| `tools/` | Scripts de trabajo |
| `docs/decisiones/`, `docs/reportes/` | Decisiones y resultados de pruebas |
| `brand/` | Logo, animación y tipografía |
| `web/` | Plantilla de la página. Se publica sola al subir cambios a `main` |

## Comandos

- `tools/check.sh`: revisa scripts, PKGBUILD, `brand.env` y el nombre. Tiene que pasar antes de cada commit.
- `tests/repo/test.sh`: comprueba que esas revisiones detecten errores de verdad.
- `tools/build-web.sh`: arma la web en `out/web/`.

## Privacidad

El repo es público. No subas mails personales, nombres de equipo, rutas de `/home` ni logs sin revisar.
