# AutoHotKeys DevOps Toolkit (AHK v2)

Toolkit de productividad para terminal y administración de sistemas (Docker/K8s/Minikube/Linux/PostgreSQL) usando AutoHotkey v2. Incluye hotstrings, hotkeys, menús contextuales y una Command Palette para ejecutar comandos comunes rápidamente.

## Requisitos
- Windows con [AutoHotkey v2](https://www.autohotkey.com/).
- Herramientas CLI instaladas según necesidad: `docker`, `kubectl`, `minikube`, `psql`, etc.
- Acceso a WSL/terminal donde se ejecutarán los comandos enviados por AHK.

## Estructura
- `script.ahk`: entrypoint; carga todos los módulos y define hotkeys globales.
- `modules/command_palette.ahk`: UI de paleta de comandos filtrable.
- `modules/commands_palette.ahk`: catálogo de comandos de la paleta.
- `modules/*_menu.ahk`: menús por dominio (Docker/K8s/Minikube/Linux/PostgreSQL/Paths).
- `modules/*_helpers.ahk`: prompts y ensamblado de comandos para cada menú.
- `modules/paths_catalog.ahk`: mapa de rutas comunes (ajustar usuario/rutas locales).
- `images/`: recursos de referencia técnica.

## Configuración rápida
1) Edita `script.ahk` y ajusta `MyConfig` (directorios de proyectos, rutas nginx, usuario por defecto, etc.).  
2) Si usas el menú de rutas, edita `modules/paths_catalog.ahk` para tu usuario y estructura; o mueve estos valores a un archivo ignorado por git y cárgalo desde ahí.  
3) (Opcional) Evita usar `credenciales.csv` plano para `^!L`; preferible SSH keys o un gestor de secretos.  
4) Ejecuta `script.ahk` con AutoHotkey v2.

## Hotkeys y hotstrings principales
- `^Space`: abre el menú principal (Docker/K8s/Minikube/Linux/Nginx/PostgreSQL + acciones rápidas).  
- `^+p`: abre la Command Palette.  
- `cdd` o `^!p`: menú de Paths (cd/nano rápido).  
- Hotstrings de Docker/K8s/Git/Nginx en `script.ahk` (ej.: `dps`, `kgetpo`, `gpl`, `ngstatus`, etc.).
- Atajos de navegación: `F3` (`cd` a proyectos), `F4` (`cd` a logs nginx), `^F4` tail de access.log.

## Menús y paleta
- Menú principal (`^Space`): agrupa submenús por dominio (incluye Nginx) con acciones comunes y prompts para IDs/paths.  
- Command Palette (`^+p`): buscador filtrable de comandos; se alimenta desde `modules/commands_palette.ahk`.  
- Menú de Paths: rutas de sistema, apps y servicios; `Shift` abre con `nano`, sin `Shift` hace `cd`.

## Consideraciones de seguridad
- No hay secretos en el repo. Sin embargo:
  - El flujo de login (`^!L`) lee `credenciales.csv` en texto plano y envía usuario/contraseña con `SendInput`; evita usarlo o cámbialo por SSH keys/gestor de secretos.
  - `PostgresqlResetPassword` escribe contraseñas en claro; prefiera manejo interactivo/seguro.
  - Hay comandos destructivos (p. ej. `docker system prune -af`, `kubectl delete`, `dropdb`, `minikube delete`, `kill -9`); úsalos con precaución. Puedes añadir confirmaciones extra o un “modo seguro”.
  - `paths_catalog.ahk` expone rutas locales; anonimiza o mueve a config fuera de control de versiones si lo publicas.

## Uso
1) Ejecuta `script.ahk` con AutoHotkey v2.  
2) En la ventana de terminal/IDE activa, usa `^Space` o `^+p` para lanzar menús/paleta.  
3) Selecciona la acción; el script envía el comando al terminal activo (la ejecución/permiso depende de tu sesión).

## Personalización
- Añade/edita entradas en `modules/commands_palette.ahk` para nuevos comandos rápidos.
- Amplía menús en `modules/*_menu.ahk` y sus helpers asociados.
- Ajusta hotstrings en `script.ahk` según tus aliases habituales.

## Licencia
MIT
