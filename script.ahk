; =====================================================================================
; == SCRIPT DEVOPS/SYSADMIN TOOLKIT - AUTOHOTKEY V2.0                                ==
; =====================================================================================
; Requiere AutoHotkey v2.0 o superior
#Requires AutoHotkey v2.0

#Include modules/docker_menu.ahk
#Include modules/docker_helpers.ahk
#Include modules/k8s_menu.ahk
#Include modules/k8s_helpers.ahk
#Include modules/linux_menu.ahk
#Include modules/linux_helpers.ahk
#Include modules/nginx_menu.ahk
#Include modules/nginx_helpers.ahk
#Include modules/minikube_menu.ahk
#Include modules/minikube_helpers.ahk
#Include modules/postgresql_menu.ahk
#Include modules/postgresql_helpers.ahk
#Include modules/command_palette.ahk
#Include modules/commands_palette.ahk
#Include modules/paths_menu.ahk

; -------------------------------------------------------------------------------------
; -- CONFIG ---
; -------------------------------------------------------------------------------------

MyConfig := {
    projects_dir: "C:\Dev",
    docker_compose_file: "C:\Users\tu_usuario\projects\mi_proyecto\docker-compose.yml",
    nginx_logs_dir: "/var/log/nginx/",
    nginx_html_ubu: "/var/www/html/",
    nginx_html_rhel: "/usr/share/nginx/html/",
    default_user: "admin"
}

; -------------------------------------------------------------------------------------
; -- HOTSTRINGS --
; -------------------------------------------------------------------------------------
; 'cdd' → muestra menú de Paths
:*X:cdd:: ShowPathsMenu()
; Hotkey alternativo (Ctrl+Alt+P)
^!p:: ShowPathsMenu()

; --- Docker ---
:*CT:dps::docker ps -a --format "table {{.ID}}\t{{.Image}}\t{{.Command}}\t{{.RunningFor}}\t{{.Status}}\t{{.Ports}}\t{{.Names}}"
:*C:dlogs::docker logs -f
:*C:dprune::docker system prune -af
:*X:dcompose::DockerComposeUp()
:*C:dstop::docker stop
:*C:dstart::docker start
:*C:drm::docker rm
:*C:drmi::docker rmi
:*C:dexec::docker exec -it
:*X:dpsql::DockerPostgresQuery()
:*C:dimg::docker images
:*C:dnetls::docker network ls
:*C:dnetrm::docker network rm
:*C:dvolls::docker volume ls
:*C:dvolrm::docker volume rm
:*C:dinfo::docker info
:*C:dstats::docker stats --no-stream
:*C:dinspect::docker inspect

; --- Kubernetes ---
:*C:getpod::kubectl get pods -o wide
:*C:delpod::kubectl delete pod

:*C:getns::kubectl get ns
:*C:getsvc::kubectl get services
:*C:desc::kubectl describe pod
:*C:klogs::kubectl logs -f
:*C:gethelp::kubectl get --help

; --- MiniKube ---
:*C:mproflist::minikube profile list

; --- Git ---
:*C:gpl::git pull
:*C:gpush::git push
:*C:gst::git status
:*C:gco::git checkout
:*C:gcm::git commit -m ""{Left}
:*C:gaa::git add .
:*C:gb::git branch
:*C:gl::git log --oneline --graph --decorate --all
:*C:gdif::git diff

; --- Nginx ---
:*C:ngreload::sudo systemctl reload nginx
:*C:ngstatus::sudo systemctl status nginx
:*C:ngstart::sudo systemctl start nginx
:*C:ngstop::sudo systemctl stop nginx
:*C:ngaccess::tail -f /var/log/nginx/access.log
:*C:ngerror::tail -f /var/log/nginx/error.log

; --- Generales ---
:*C:myip::curl ifconfig.me
:*C:lss::ls -latr

; -------------------------------------------------------------------------------------
; -- HOTKEYS CONTEXTUALS --
; "Window Spy"
; ahk_exe WindowsTerminal.exe  -> Windows Terminal
; ahk_class PuTTY              -> PuTTY
; ahk_class MobaXterm          -> MobaXterm
; -------------------------------------------------------------------------------------
#HotIf WinActive("ahk_exe WindowsTerminal.exe") || WinActive("ahk_class PuTTY") || WinActive("ahk_class MobaXterm") ||
WinActive("ahk_exe cmd.exe") || WinActive("ahk_exe ubuntu.exe") || WinActive("ahk_exe Code.exe") || WinActive(
    "ahk_exe Code-Insiders.exe") || WinActive("ahk_exe devenv.exe") || WinActive("ahk_exe Cursor.exe") || WinActive(
        "ahk_exe Windsurf.exe") || WinActive("ahk_exe VSCodium.exe") || WinActive("ahk_exe Antigravity IDE.exe")

^Space::
{
    mainMenu := Menu()
    dockerMenu := GetDockerMenu()
    k8sMenu := GetK8sMenu()
    minikubeMenu := GetMinikubeMenu()
    linuxMenu := GetLinuxMenu()
    nginxMenu := GetNginxMenu()
    postgresqlMenu := GetPostgresqlMenu()

    mainMenu.Add("Docker", dockerMenu)
    mainMenu.Add("Kubernetes", k8sMenu)
    mainMenu.Add("MiniKube", minikubeMenu)
    mainMenu.Add("Linux", linuxMenu)
    mainMenu.Add("Nginx", nginxMenu)
    mainMenu.Add("PostgreSQL", postgresqlMenu)
    mainMenu.Add("-", (*) => "")
    mainMenu.Add("Recargar Nginx", (*) => SendInput("sudo systemctl reload nginx{Enter}"))
    mainMenu.Show()

}

; -------------------------------------------------------------------------------------
; --- Atajos para navegar a directorios comunes ---
F3:: SendInput("cd " MyConfig.projects_dir "{Enter}")
F4:: SendInput("cd " MyConfig.nginx_logs_dir "{Enter}")
^F4:: SendInput("tail -f " MyConfig.nginx_logs_dir "/access.log{Enter}") ; Ejemplo de tail a un log

; --- Atajo para buscar en el historial de comandos (muy útil) ---
^r:: SendInput("{Ctrl down}r{Ctrl up}")

; --- SSH a un servidor predefinido (usando ~/.ssh/config) ---
; Reemplaza 'mi-servidor-alias' con el alias que definiste en tu archivo de config.
F12:: SendInput("ssh mi-servidor-alias{Enter}")

#HotIf ; Finaliza el bloque contextual

; -------------------------------------------------------------------------------------
; -- HOTKEYS GLOBALES (FUNCIONAN EN CUALQUIER LUGAR) --
; -------------------------------------------------------------------------------------

; --- Ejemplo de login automático LEYENDO DE UN ARCHIVO CSV ---
; ADVERTENCIA: ¡Esto sigue siendo inseguro! Usa SSH keys siempre que sea posible.
; Crea un archivo llamado "credenciales.csv" en la misma carpeta del script con el formato:
; nombre_servidor,usuario,contraseña
;
; Ejemplo de credenciales.csv:
; server-prod-1,root,P@ssw0rdS3gur0
; server-dev-5,admin,123456
;
^!L:: ; Ctrl+Alt+L para lanzar el login
{
    serverName := A_Clipboard
    if (serverName == "") { ; Corrección: Usar == para comparación
        MsgBox "El portapapeles está vacío. Copia el nombre del servidor primero."
        return
    }

    credFile := A_ScriptDir . "\credenciales.csv"
    if !FileExist(credFile) {
        MsgBox "No se encontró el archivo 'credenciales.csv' en " . A_ScriptDir
        return
    }

    found := false
    try {
        loop read, credFile {
            if InStr(A_LoopReadLine, ",") { ; Verifica si la línea contiene una coma.
                line := StrSplit(A_LoopReadLine, ",")
                if (Trim(line[1]) == Trim(serverName)) { ; Corrección: Usar == para comparación
                    user := Trim(line[2])
                    pass := Trim(line[3])
                    SendInput("su - {user}{Enter}")
                    Sleep(200) ; Espera para que el prompt de contraseña aparezca
                    SendInput("{pass}{Enter}")
                    found := true
                    break
                }
            }
        }
    } catch as e {
        MsgBox "Error al leer el archivo de credenciales: " . e.Message
    }

    if !found {
        ToolTip("No se encontraron credenciales para: " . serverName, 0, 0, 2)
        Sleep(2000)
        ToolTip
    }
}

^+p:: CommandPalette.Open()

InitPalette()