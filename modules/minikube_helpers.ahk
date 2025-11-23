; =========================
; Funciones
; =========================

; ----- Basic -----
MkStart(*) {
    prof := InputBox("Perfil (opcional, ej: dev)", "minikube start -p").Value
    driver := InputBox("Driver (docker/hyperv/wsl2/none)", "driver (opcional)").Value
    cpus := InputBox("CPUs (ej: 4)", "cpus (opcional)").Value
    mem := InputBox("Memoria MB (ej: 8192)", "memory (opcional)").Value
    kver := InputBox("Versión K8s (ej: v1.29.6) (opcional)", "kubernetes-version").Value
    rt := InputBox("Runtime (docker/containerd/crio) (opcional)", "container-runtime").Value
    addons := InputBox("Addons (csv ej: ingress,metrics-server) (opcional)", "addons").Value

    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    cmd .= " start"
    if driver
        cmd .= " --driver=" . driver
    if cpus
        cmd .= " --cpus=" . cpus
    if mem
        cmd .= " --memory=" . mem
    if kver
        cmd .= " --kubernetes-version=" . kver
    if rt
        cmd .= " --container-runtime=" . rt
    if addons
        cmd .= " --addons=" . addons
    SendInput(cmd . "{Enter}")
}
MkStatus(*) {
    prof := InputBox("Perfil (opcional)", "minikube status -p").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    cmd .= " status"
    SendInput(cmd . "{Enter}")
}
MkStop(*) {
    prof := InputBox("Perfil (opcional)", "minikube stop -p").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    cmd .= " stop"
    SendInput(cmd . "{Enter}")
}
MkDelete(*) {
    prof := InputBox("Perfil (opcional)", "minikube delete -p").Value
    confirm := MsgBox("¿Seguro que quieres borrar el cluster local" . (prof ? " [" . prof . "]" : "") . "?", "minikube delete", "YesNo")
    if (confirm = "Yes") {
        cmd := "minikube"
        if prof
            cmd .= " -p " . prof
        cmd .= " delete --all=false"
        SendInput(cmd . "{Enter}")
    }
}
MkPause(*) {
    prof := InputBox("Perfil (opcional)", "minikube pause -p").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    cmd .= " pause"
    SendInput(cmd . "{Enter}")
}
MkUnpause(*) {
    prof := InputBox("Perfil (opcional)", "minikube unpause -p").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    cmd .= " unpause"
    SendInput(cmd . "{Enter}")
}

; ----- Images -----
MkDockerEnv(*) {
    prof := InputBox("Perfil (opcional)", "docker-env -p").Value
    shell := InputBox("Shell (powershell|bash|cmd)", "docker-env").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    if (shell = "powershell") {
        cmd .= " docker-env | Invoke-Expression"
    } else if (shell = "bash") {
        cmd .= " docker-env"
        ; eval $(...) solo funciona en shells tipo bash
        cmd := "eval $(" . cmd . ")"
    } else if (shell = "cmd") {
        cmd .= " docker-env --shell=cmd"
    } else {
        cmd .= " docker-env"
    }
    SendInput(cmd . "{Enter}")
}
MkPodmanEnv(*) {
    prof := InputBox("Perfil (opcional)", "podman-env -p").Value
    shell := InputBox("Shell (powershell|bash|cmd)", "podman-env").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    if (shell = "powershell") {
        cmd .= " podman-env | Invoke-Expression"
    } else if (shell = "bash") {
        cmd .= " podman-env"
        cmd := "eval $(" . cmd . ")"
    } else if (shell = "cmd") {
        cmd .= " podman-env --shell=cmd"
    } else {
        cmd .= " podman-env"
    }
    SendInput(cmd . "{Enter}")
}
MkCacheAdd(*) {
    img := InputBox("Imagen a cachear (ej: nginx:1.27)", "minikube cache add").Value
    if img
        SendInput("minikube cache add " . img . "{Enter}")
}
MkCacheDel(*) {
    img := InputBox("Imagen a quitar (ej: nginx:1.27)", "minikube cache delete").Value
    if img
        SendInput("minikube cache delete " . img . "{Enter}")
}
MkImageBuild(*) {
    path := DirSelect("", 3, "Directorio con Dockerfile (o cancelar)")
    if path {
        tag := InputBox("Tag (ej: demo:latest)", "minikube image build").Value
        if tag
            SendInput("minikube image build -t " . tag . " '`"' . path . '`"'{Enter}")
        return
    }
    ; Alternativa: seleccionar archivo Dockerfile
    file := FileSelect("Dockerfile", "Selecciona Dockerfile (opcional)")
    if file {
        tag := InputBox("Tag (ej: demo:latest)", "minikube image build").Value
        if tag
            SendInput("minikube image build -t " . tag . " -f '`"' . file . '`"' .{Enter}")
    }
}
MkImageLoad(*) {
    src := InputBox("Tar de imagen o nombre local (ej: demo:latest)", "minikube image load").Value
    if src
        SendInput("minikube image load " . src . "{Enter}")
}
MkImageRm(*) {
    img := InputBox("Imagen a borrar del daemon de minikube", "minikube image rm").Value
    if img
        SendInput("minikube image rm " . img . "{Enter}")
}

; ----- Config & Management -----
MkAddonEnable(*) {
    name := InputBox("Addon a habilitar (ej: ingress, metrics-server)", "minikube addons enable").Value
    if name
        SendInput("minikube addons enable " . name . "{Enter}")
}
MkAddonDisable(*) {
    name := InputBox("Addon a deshabilitar (ej: ingress)", "minikube addons disable").Value
    if name
        SendInput("minikube addons disable " . name . "{Enter}")
}
MkConfigSet(*) {
    pair := InputBox("Clave=Valor (ej: cpus=4, memory=8192, driver=docker)", "minikube config set").Value
    if pair
        SendInput("minikube config set " . pair . "{Enter}")
}
MkConfigUnset(*) {
    key := InputBox("Clave a eliminar (ej: memory)", "minikube config unset").Value
    if key
        SendInput("minikube config unset " . key . "{Enter}")
}
MkProfileSet(*) {
    name := InputBox("Nombre de perfil (ej: dev, lab)", "minikube profile").Value
    if name
        SendInput("minikube profile " . name . "{Enter}")
}
MkUpdateContext(*) {
    prof := InputBox("Perfil (opcional)", "minikube update-context -p").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    cmd .= " update-context"
    SendInput(cmd . "{Enter}")
}

; ----- Networking -----
MkServiceUrl(*) {
    svc := InputBox("Service (ej: svc/miapp o miapp)", "minikube service --url").Value
    if !svc
        return
    ns := InputBox("Namespace (opcional, ej: default)", "-n").Value
    cmd := "minikube service " . svc . " --url"
    if ns
        cmd .= " -n " . ns
    SendInput(cmd . "{Enter}")
}

; ----- Advanced -----
MkMount(*) {
    hostDir := DirSelect("", 3, "Directorio local a montar")
    if !hostDir
        return
    mountPoint := InputBox("Punto destino en minikube (ej: /mnt/share)", "minikube mount").Value
    if !mountPoint
        mountPoint := "/mnt/share"
    SendInput("minikube mount '`"' . hostDir . '`"':" . mountPoint . "{Enter}")
}
MkSSH(*) {
    SendInput("minikube ssh{Enter}")
}
MkNodeCmd(*) {
    op := InputBox("Operación (add|delete|list)", "minikube node").Value
    if !op
        return
    if (op = "list") {
        SendInput("minikube node list{Enter}")
        return
    }
    if (op = "add") {
        cpus := InputBox("CPUs nodo (opcional)", "node add").Value
        mem := InputBox("Memoria MB (opcional)", "node add").Value
        cmd := "minikube node add"
        if cpus
            cmd .= " --cpus=" . cpus
        if mem
            cmd .= " --memory=" . mem
        SendInput(cmd . "{Enter}")
        return
    }
    if (op = "delete") {
        name := InputBox("Nombre de nodo (ej: m02)", "node delete").Value
        if name
            SendInput("minikube node delete " . name . "{Enter}")
    }
}
MkCpInto(*) {
    src := FileSelect("", "Selecciona archivo origen (host)")
    if !src
        return
    dst := InputBox("Destino en minikube (ej: /tmp/archivo)", "minikube cp").Value
    if dst
        SendInput("minikube cp '`"' . src . '`"' " . dst . "{Enter}")
}

; ----- Troubleshooting -----
MkSSHKey(*) {
    node := InputBox("Nodo (opcional, ej: m01)", "minikube ssh-key").Value
    cmd := "minikube ssh-key"
    if node
        cmd .= " -n " . node
    SendInput(cmd . "{Enter}")
}
MkSSHHost(*) {
    node := InputBox("Nodo (opcional, ej: m01)", "minikube ssh-host").Value
    cmd := "minikube ssh-host"
    if node
        cmd .= " -n " . node
    SendInput(cmd . "{Enter}")
}
MkIP(*) {
    node := InputBox("Nodo (opcional, ej: m01)", "minikube ip").Value
    cmd := "minikube ip"
    if node
        cmd .= " -n " . node
    SendInput(cmd . "{Enter}")
}
MkLogs(*) {
    prof := InputBox("Perfil (opcional)", "minikube logs -p").Value
    lines := InputBox("Tail líneas (opcional, ej: 200)", "--tail").Value
    cmd := "minikube"
    if prof
        cmd .= " -p " . prof
    cmd .= " logs"
    if lines
        cmd .= " --tail=" . lines
    SendInput(cmd . "{Enter}")
}

; ----- Other -----
MkCompletion(*) {
    shell := InputBox("Shell (bash|zsh|powershell|fish)", "minikube completion").Value
    if shell
        SendInput("minikube completion " . shell . "{Enter}")
}
MkLicense(*) {
    outDir := DirSelect("", 3, "Directorio destino de licencias")
    if outDir
        SendInput("minikube license --save-path '`"' . outDir . '`"'{Enter}")
}