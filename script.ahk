; =====================================================================================
; == SCRIPT DEVOPS/SYSADMIN TOOLKIT - AUTOHOTKEY V2.0                                ==
; =====================================================================================
; Requiere AutoHotkey v2.0 o superior
#Requires AutoHotkey v2.0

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

; --- Docker ---
:*CT:dps::docker ps -a --format "table {{.ID}}\t{{.Image}}\t{{.Command}}\t{{.RunningFor}}\t{{.Status}}\t{{.Ports}}\t{{.Names}}"
:*C:dlogs::docker logs -f 
:*C:dprune::docker system prune -af
:*C:dcompose::docker-compose -f "{MyConfig.docker_compose_file}" up -d

; --- Kubernetes ---
:*C:kgetpo::kubectl get pods -o wide
:*C:kgetsvc::kubectl get services
:*C:kdesc::kubectl describe pod 
:*C:klogs::kubectl logs -f 

; --- Git ---
:*C:gpl::git pull
:*C:gst::git status
:*C:gcm::git commit -m ""{Left} ; Deja el cursor dentro de las comillas

; --- Generales ---
:*C:myip::curl ifconfig.me

; -------------------------------------------------------------------------------------
; -- HOTKEYS CONTEXTUALS --
; "Window Spy"
; ahk_exe WindowsTerminal.exe  -> Windows Terminal
; ahk_class PuTTY              -> PuTTY
; ahk_class MobaXterm          -> MobaXterm
; -------------------------------------------------------------------------------------
#HotIf WinActive("ahk_exe WindowsTerminal.exe") || WinActive("ahk_class PuTTY") || WinActive("ahk_class MobaXterm" || WinActive("ahk_exe cmd.exe")
)

; --- MENÚ PRINCIPAL: Presiona Ctrl+Espacio para mostrar un menú de comandos ---
^Space::
{
    ; Crear el menú principal
    mainMenu := Menu()
    
    ; =================================================================
    ; == SUB-MENÚ  DOCKER ==
    ; =================================================================
    dockerMenu := Menu()
    containerMenu := Menu()
    imageMenu := Menu()
    composeMenu := Menu()

    ; --- Menú Principal de Docker ---
    dockerMenu.Add("Listar Contenedores (ps -a)", (*) => SendInput("docker ps -a{Enter}"))
    dockerMenu.Add("Ver Stats en Vivo (stats)", (*) => SendInput("docker stats{Enter}"))
    dockerMenu.Add("-", (*) => "")  
    
    ; --- Sub-menú: Gestión de Contenedores ---
    containerMenu.Add("Iniciar Contenedor", (*) => ManageContainer("start"))
    containerMenu.Add("Detener Contenedor", (*) => ManageContainer("stop"))
    containerMenu.Add("Reiniciar Contenedor", (*) => ManageContainer("restart"))
    containerMenu.Add("Inspeccionar Contenedor", (*) => InspectResource("container"))
    containerMenu.Add("Logs de Contenedor", DockerLogs)
    containerMenu.Add("Exec en Contenedor", DockerExec)
    containerMenu.Add("-", (*) => "") 
    containerMenu.Add("Eliminar Contenedor...", RemoveContainer) ; Con confirmación
    dockerMenu.Add("Gestión de Contenedores", containerMenu)

    ; --- Sub-menú: Gestión de Imágenes ---
    imageMenu.Add("Listar Imágenes", (*) => SendInput("docker images{Enter}"))
    imageMenu.Add("Eliminar Imagen...", RemoveImage) ; Con confirmación
    imageMenu.Add("-", (*) => "") 
    imageMenu.Add("Eliminar Imágenes sin usar (prune)", (*) => SendInput("docker image prune -f{Enter}"))
    dockerMenu.Add("Gestión de Imágenes", imageMenu)
    
    ; --- Sub-menú: Docker Compose ---
    composeMenu.Add("Compose Up (-d)", (*) => SendInput("docker-compose up -d{Enter}"))
    composeMenu.Add("Compose Down", (*) => SendInput("docker-compose down{Enter}"))
    composeMenu.Add("Compose Logs", DockerComposeLogs)
    composeMenu.Add("Compose Build", (*) => SendInput("docker-compose build{Enter}"))
    dockerMenu.Add("Docker Compose", composeMenu)

    dockerMenu.Add("-", (*) => "") 
    dockerMenu.Add("Limpiar Sistema Completo (prune -af)", (*) => SendInput("docker system prune -af{Enter}"))

    ; =================================================================
    ; == SUB-MENÚ DE KUBERNETES (EXPANDIDO) ==
    ; =================================================================
    k8sMenu := Menu()
    k8sResourceMenu := Menu()
    k8sPodMenu := Menu()
    k8sConfigMenu := Menu()
    k8sClusterMenu := Menu()

    ; --- Menú Principal de Kubernetes ---
    k8sMenu.Add("Listar TODO en namespace actual (get all)", (*) => SendInput("kubectl get all{Enter}"))
    k8sMenu.Add("-", (*) => "")

    ; --- Sub-menú: Gestión de Recursos ---
    k8sResourceMenu.Add("Listar Pods (-o wide)", (*) => SendInput("kubectl get pods -o wide{Enter}"))
    k8sResourceMenu.Add("Listar Services", (*) => SendInput("kubectl get services{Enter}"))
    k8sResourceMenu.Add("Listar Deployments", (*) => SendInput("kubectl get deployments{Enter}"))
    k8sResourceMenu.Add("Listar Namespaces", (*) => SendInput("kubectl get namespaces{Enter}"))
    k8sResourceMenu.Add("-", (*) => "")
    k8sResourceMenu.Add("Describir un Recurso...", K8sDescribeResource)
    k8sResourceMenu.Add("Eliminar un Recurso...", K8sDeleteResource) ; Con confirmación
    k8sResourceMenu.Add("Aplicar un manifiesto YAML...", K8sApplyManifest)
    k8sMenu.Add("Gestión de Recursos", k8sResourceMenu)

    ; --- Sub-menú: Interacción con Pods ---
    k8sPodMenu.Add("Logs de Pod...", K8sLogs)
    k8sPodMenu.Add("Exec en Pod (shell)...", K8sExec)
    k8sPodMenu.Add("Port-Forward a Pod...", K8sPortForward)
    k8sMenu.Add("Interacción con Pods", k8sPodMenu)

    ; --- Sub-menú: Gestión de Configuración ---
    k8sConfigMenu.Add("Ver config actual (view)", (*) => SendInput("kubectl config view{Enter}"))
    k8sConfigMenu.Add("Listar Contextos", (*) => SendInput("kubectl config get-contexts{Enter}"))
    k8sConfigMenu.Add("Cambiar de Contexto...", K8sSwitchContext)
    k8sConfigMenu.Add("-", (*) => "")
    k8sConfigMenu.Add("Ver namespace actual", (*) => SendInput("kubectl config view --minify -o jsonpath='{.contexts[0].context.namespace}'{Enter}"))
    k8sConfigMenu.Add("Cambiar de Namespace...", K8sSwitchNamespace)
    k8sMenu.Add("Gestión de Configuración", k8sConfigMenu)

    ; --- Sub-menú: Operaciones de Cluster ---
    k8sClusterMenu.Add("Ver estado de los Nodos", (*) => SendInput("kubectl get nodes -o wide{Enter}"))
    k8sClusterMenu.Add("Ver uso de recursos de Nodos (top node)", (*) => SendInput("kubectl top node{Enter}"))
    k8sClusterMenu.Add("Reiniciar un Deployment...", K8sRolloutRestart)
    k8sMenu.Add("Operaciones de Cluster", k8sClusterMenu)
    
    ; Añadir sub-menús al menú principal
    mainMenu.Add("Docker", dockerMenu)
    mainMenu.Add("Kubernetes", k8sMenu)
    mainMenu.Add("-", (*) => "")
    mainMenu.Add("Recargar Nginx", (*) => SendInput("sudo systemctl reload nginx{Enter}"))
    
    mainMenu.Show()
}

; =================================================================
; == FUNCIONES HELPER PARA DOCKER ==
; =================================================================

; --- Función para iniciar/detener/reiniciar un contenedor ---
ManageContainer(action)
{
    result := InputBox("ID o Nombre del Contenedor:", "Docker " . action)
    if result.Value
        SendInput("docker " . action . " " . result.Value . "{Enter}")
}

; --- Función para hacer 'exec' en un contenedor ---
DockerExec(*)
{
    result := InputBox("ID o Nombre del Contenedor:", "Docker Exec")
    if result.Value
        SendInput("docker exec -it " . result.Value . " /bin/bash{Enter}")
}

; --- Función para ver los logs de un contenedor ---
DockerLogs(*)
{
    result := InputBox("ID o Nombre del Contenedor:", "Docker Logs")
    if result.Value
        SendInput("docker logs -f " . result.Value . "{Enter}")
}

; --- Función para inspeccionar un recurso (contenedor o imagen) ---
InspectResource(resourceType)
{
    result := InputBox("ID o Nombre del " . resourceType . ":", "Docker Inspect")
    if result.Value
        SendInput("docker inspect " . result.Value . "{Enter}")
}

; --- Función para ELIMINAR un contenedor con confirmación ---
RemoveContainer(*)
{
    result := InputBox("ID o Nombre del Contenedor a ELIMINAR:", "Eliminar Contenedor")
    if result.Value {
        response := MsgBox("¿Estás seguro que quieres eliminar permanentemente el contenedor '" . result.Value . "'?", "Confirmación Requerida", "YesNo")
        if response = "Yes"
            SendInput("docker rm " . result.Value . "{Enter}")
    }
}

; --- Función para ELIMINAR una imagen con confirmación ---
RemoveImage(*)
{
    result := InputBox("ID o Nombre de la Imagen a ELIMINAR:", "Eliminar Imagen")
    if result.Value {
        response := MsgBox("¿Estás seguro que quieres eliminar permanentemente la imagen '" . result.Value . "'?", "Confirmación Requerida", "YesNo")
        if response = "Yes"
            SendInput("docker rmi " . result.Value . "{Enter}")
    }
}

; --- Función para ver los logs de un servicio de Docker Compose ---
DockerComposeLogs(*)
{
    result := InputBox("Nombre del Servicio (opcional, dejar vacío para todos):", "Docker Compose Logs")
    SendInput("docker-compose logs -f " . result.Value . "{Enter}")
}

; =================================================================
; == FUNCIONES HELPER PARA KUBERNETES ==
; =================================================================

; --- Función para ver los logs de un Pod ---
K8sLogs(*)
{
    result := InputBox("Nombre del Pod:", "Kubernetes Logs")
    if result.Value
        SendInput("kubectl logs -f " . result.Value . "{Enter}")
}

; --- Función para iniciar una shell en un Pod ---
K8sExec(*)
{
    result := InputBox("Nombre del Pod:", "Kubernetes Exec")
    if result.Value
        SendInput("kubectl exec -it " . result.Value . " -- /bin/sh{Enter}")
}

; --- Función para describir un recurso (pod, service, deployment, etc.) ---
K8sDescribeResource(*)
{
    resourceType := InputBox("Tipo de Recurso (pod, svc, deploy, etc.):", "Describir Recurso")
    if !resourceType.Value
        return
    
    resourceName := InputBox("Nombre del Recurso '" . resourceType.Value . "':", "Describir Recurso")
    if resourceName.Value
        SendInput("kubectl describe " . resourceType.Value . " " . resourceName.Value . "{Enter}")
}

; --- Función para ELIMINAR un recurso con confirmación ---
K8sDeleteResource(*)
{
    resourceType := InputBox("Tipo de Recurso (pod, svc, deploy, etc.):", "Eliminar Recurso")
    if !resourceType.Value
        return
    
    resourceName := InputBox("Nombre del Recurso a ELIMINAR:", "Eliminar Recurso")
    if resourceName.Value {
        response := MsgBox("¿Estás seguro que quieres eliminar '" . resourceName.Value . "' (" . resourceType.Value . ")?", "Confirmación Requerida", "YesNo")
        if response = "Yes"
            SendInput("kubectl delete " . resourceType.Value . " " . resourceName.Value . "{Enter}")
    }
}

; --- Función para hacer port-forward a un pod ---
K8sPortForward(*)
{
    podName := InputBox("Nombre del Pod:", "Port Forward")
    if !podName.Value
        return
    
    ports := InputBox("Puertos (ej: 8080:80):", "Port Forward")
    if ports.Value
        SendInput("kubectl port-forward " . podName.Value . " " . ports.Value . "{Enter}")
}

; --- Función para cambiar el contexto actual ---
K8sSwitchContext(*)
{
    result := InputBox("Nombre del Contexto:", "Cambiar Contexto")
    if result.Value
        SendInput("kubectl config use-context " . result.Value . "{Enter}")
}

; --- Función para cambiar el namespace por defecto del contexto actual ---
K8sSwitchNamespace(*)
{
    result := InputBox("Nombre del Namespace:", "Cambiar Namespace")
    if result.Value
        SendInput("kubectl config set-context --current --namespace=" . result.Value . "{Enter}")
}

; --- Función para reiniciar un deployment ---
K8sRolloutRestart(*)
{
    result := InputBox("Nombre del Deployment:", "Reiniciar Deployment")
    if result.Value
        SendInput("kubectl rollout restart deployment " . result.Value . "{Enter}")
}

; --- Función para aplicar un manifiesto desde un archivo ---
K8sApplyManifest(*)
{
    filePath := FileSelect("*.yaml; *.yml; *.json", "Selecciona un manifiesto para aplicar")
    if filePath
        SendInput("kubectl apply -f " . filePath . "{Enter}")
}

; -------------------------------------------------------------------------------------
; --- Atajos para navegar a directorios comunes ---
F3::SendInput("cd " MyConfig.projects_dir "{Enter}")
F4::SendInput("cd " MyConfig.nginx_logs_dir "{Enter}")
^F4::SendInput("tail -f " MyConfig.nginx_logs_dir "/access.log{Enter}") ; Ejemplo de tail a un log


; --- Atajo para buscar en el historial de comandos (muy útil) ---
^r::SendInput("{Ctrl down}r{Ctrl up}")

; --- SSH a un servidor predefinido (usando ~/.ssh/config) ---
; Reemplaza 'mi-servidor-alias' con el alias que definiste en tu archivo de config.
F12::SendInput("ssh mi-servidor-alias{Enter}")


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
   Try {
       Loop Read, credFile
       {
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
   } Catch as e {
       MsgBox "Error al leer el archivo de credenciales: " . e.Message
   }

    if !found {
        ToolTip("No se encontraron credenciales para: " . serverName, 0, 0, 2)
        Sleep(2000)
        ToolTip
    }
}