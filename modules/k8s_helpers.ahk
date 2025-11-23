; =========================
; Funciones auxiliares
; =========================

; --- BEGINNER ---
K8sCreateFromFile(*) {
    filePath := FileSelect("", "Selecciona manifiesto para create", "", "Manifiestos (*.yaml; *.yml; *.json)")
    if filePath {
        ; Convertir ruta Windows -> Linux con wslpath
        ;RunWait("wsl wslpath " . """" . filePath . """", , "Hide", &linuxPath)
        linuxPath := Trim(linuxPath, "`r`n")  ; limpiar saltos de línea
        SendInput("kubectl create -f " . linuxPath . "{Enter}")
    }
}
K8sExpose(*) {
    kind := InputBox("Tipo (ej: deploy, svc, pod)", "Expose").Value
    if !kind
        return
    name := InputBox("Nombre del recurso", "Expose").Value
    if !name
        return
    port := InputBox("Service --port (ej: 80)", "Expose").Value
    tport := InputBox("TargetPort (ej: 8080) (opcional)", "Expose").Value
    stype := InputBox("Tipo de Service (ClusterIP/NodePort/LoadBalancer)", "Expose").Value
    cmd := "kubectl expose " . kind . "/" . name . " --port=" . port
    if tport
        cmd .= " --target-port=" . tport
    if stype
        cmd .= " --type=" . stype
    SendInput(cmd . "{Enter}")
}
K8sRun(*) {
    name := InputBox("Nombre del pod/deploy", "kubectl run").Value
    if !name
        return
    image := InputBox("Imagen (ej: nginx:1.27)", "kubectl run").Value
    if !image
        return
    ports := InputBox("Puertos a exponer (ej: 80,443) (opcional)", "kubectl run").Value
    ns := InputBox("Namespace (opcional)", "kubectl run").Value
    cmd := "kubectl run " . name . " --image=" . image
    if ports
        cmd .= " --port=" . ports
    if ns
        cmd .= " -n " . ns
    SendInput(cmd . "{Enter}")
}
K8sSetImage(*) {
    deploy := InputBox("Deployment (nombre)", "set image").Value
    if !deploy
        return
    container := InputBox("Contenedor (nombre)", "set image").Value
    image := InputBox("Nueva imagen (repo:tag)", "set image").Value
    if !(container && image)
        return
    SendInput("kubectl set image deploy/" . deploy . " " . container . "=" . image . " --record{Enter}")
}
K8sSetEnv(*) {
    deploy := InputBox("Deployment (nombre)", "set env").Value
    if !deploy
        return
    kv := InputBox("Clave=Valor (ej: LOG_LEVEL=info)", "set env").Value
    if !kv
        return
    SendInput("kubectl set env deploy/" . deploy . " " . kv . "{Enter}")
}

; --- INTERMEDIATE ---
K8sExplain(*) {
    r := InputBox("Recurso (ej: deploy, pod, svc.spec)", "kubectl explain").Value
    if r
        SendInput("kubectl explain " . r . " --recursive{Enter}")
}
K8sGetCustom(*) {
    q := InputBox("get ¿qué? (ej: pods -A -o wide -l app=web)", "kubectl get").Value
    if q
        SendInput("kubectl get " . q . "{Enter}")
}
K8sEdit(*) {
    kind := InputBox("Tipo (ej: deploy, svc, cm, secret)", "kubectl edit").Value
    if !kind
        return
    name := InputBox("Nombre", "kubectl edit").Value
    if !name
        return
    SendInput("kubectl edit " . kind . " " . name . "{Enter}")
}

; --- DEPLOY ---
K8sRolloutStatus(*) {
    name := InputBox("Deployment (nombre)", "rollout status").Value
    if name
        SendInput("kubectl rollout status deploy/" . name . " --timeout=120s{Enter}")
}
K8sRolloutHistory(*) {
    name := InputBox("Deployment (nombre)", "rollout history").Value
    if name
        SendInput("kubectl rollout history deploy/" . name . "{Enter}")
}
K8sRolloutUndo(*) {
    name := InputBox("Deployment (nombre)", "rollout undo").Value
    if name
        SendInput("kubectl rollout undo deploy/" . name . "{Enter}")
}
K8sRolloutRestart(*) {
    result := InputBox("Nombre del Deployment:", "Reiniciar Deployment")
    if result.Value
        SendInput("kubectl rollout restart deployment " . result.Value . "{Enter}")
}
K8sScale(*) {
    target := InputBox("Recurso (ej: deploy/miapp)", "scale").Value
    if !target
        return
    replicas := InputBox("Réplicas (ej: 3)", "scale").Value
    if replicas
        SendInput("kubectl scale " . target . " --replicas=" . replicas . "{Enter}")
}
K8sAutoscale(*) {
    target := InputBox("Recurso (ej: deploy/miapp)", "autoscale").Value
    if !target
        return
    min := InputBox("mín (ej: 2)", "autoscale").Value
    max := InputBox("máx (ej: 10)", "autoscale").Value
    cpu := InputBox("CPU % (ej: 80)", "autoscale").Value
    cmd := "kubectl autoscale " . target
    if min
        cmd .= " --min=" . min
    if max
        cmd .= " --max=" . max
    if cpu
        cmd .= " --cpu-percent=" . cpu
    SendInput(cmd . "{Enter}")
}

; --- CLUSTER MGMT ---
K8sCordon(*) {
    node := InputBox("Nodo (nombre)", "cordon").Value
    if node
        SendInput("kubectl cordon " . node . "{Enter}")
}
K8sUncordon(*) {
    node := InputBox("Nodo (nombre)", "uncordon").Value
    if node
        SendInput("kubectl uncordon " . node . "{Enter}")
}
K8sDrain(*) {
    node := InputBox("Nodo (nombre)", "drain").Value
    if !node
        return
    SendInput("kubectl drain " . node . " --ignore-daemonsets --delete-emptydir-data --force{Enter}")
}
K8sTaint(*) {
    node := InputBox("Nodo (nombre)", "taint").Value
    if !node
        return
    kv := InputBox("Clave=Valor:Efecto (ej: dedicated=db:NoSchedule)", "taint").Value
    if kv
        SendInput("kubectl taint nodes " . node . " " . kv . " --overwrite{Enter}")
}

; --- TROUBLESHOOT / PODS ---
K8sLogs(*) {
    result := InputBox("Pod (nombre)  [opcional: -c contenedor]", "Kubernetes Logs (usa -c si aplica)")
    if result.Value
        SendInput("kubectl logs -f " . result.Value . " --since=10m{Enter}")
}
K8sAttach(*) {
    result := InputBox("Pod/Contenedor (ej: POD -c app)", "kubectl attach").Value
    if result
        SendInput("kubectl attach -it " . result . "{Enter}")
}
K8sExec(*) {
    result := InputBox("Pod (y opcional: -c contenedor)", "kubectl exec").Value
    if result
        SendInput("kubectl exec -it " . result . " -- /bin/sh{Enter}")
}
K8sPortForward(*) {
    podName := InputBox("Pod o svc (ej: pod/mipod o svc/miapp)", "Port Forward").Value
    if !podName
        return
    ports := InputBox("Puertos (ej: 8080:80)", "Port Forward").Value
    if ports
        SendInput("kubectl port-forward " . podName . " " . ports . "{Enter}")
}
K8sCp(*) {
    from := InputBox("Desde (ej: default/mipod:/var/log/app.log)", "kubectl cp").Value
    if !from
        return
    to := InputBox("Hacia (ej: C:\\\\tmp\\\\app.log)", "kubectl cp").Value
    if to
        SendInput("kubectl cp " . from . " " . to . "{Enter}")
}
K8sAuthCanI(*) {
    verb := InputBox("Verbo (get, list, create, patch...)", "auth can-i").Value
    if !verb
        return
    res := InputBox("Recurso (pods, deploy, pods/log...)", "auth can-i").Value
    ns := InputBox("Namespace (opcional)", "auth can-i").Value
    cmd := "kubectl auth can-i " . verb . " " . res
    if ns
        cmd .= " -n " . ns
    SendInput(cmd . "{Enter}")
}
K8sDebug(*) {
    pod := InputBox("Pod (target)", "kubectl debug").Value
    if !pod
        return
    image := InputBox("Imagen ephemeral (ej: busybox)", "kubectl debug").Value
    if !image
        image := "busybox"
    target := InputBox("Contenedor a apuntar (opcional)", "kubectl debug --target").Value
    cmd := "kubectl debug -it " . pod . " --image=" . image
    if target
        cmd .= " --target=" . target
    cmd .= " -- /bin/sh"
    SendInput(cmd . "{Enter}")
}

; --- ADVANCED ---
K8sDiffFile(*) {
    filePath := FileSelect("*.yaml; *.yml; *.json", "Selecciona manifiesto para diff")
    if filePath
        SendInput("kubectl diff -f '`"' . filePath . '`"'{Enter}")
}
K8sApplyManifest(*) {
    filePath := FileSelect("*.yaml; *.yml; *.json", "Selecciona un manifiesto para apply")
    if filePath
        SendInput("kubectl apply -f '`"' . filePath . '`"'{Enter}")
}
K8sPatch(*) {
    target := InputBox("Recurso (ej: deploy/miapp)", "kubectl patch").Value
    if !target
        return
    ptype := InputBox("Tipo (merge|json|strategic)", "kubectl patch").Value
    if !ptype
        ptype := "merge"
    payload := InputBox("Payload (-p) JSON (ej: {'`"'spec'`"':{'`"'replicas'`"':4}})", "kubectl patch").Value
    if payload
        SendInput("kubectl patch " . target . " --type " . ptype . " -p " . '`"' . payload . '`"' . "{Enter}")
}
K8sReplace(*) {
    filePath := FileSelect("*.yaml; *.yml; *.json", "Selecciona manifiesto para replace")
    if filePath
        SendInput("kubectl replace -f '`"' . filePath . '`"' --force{Enter}")
}
K8sWait(*) {
    target := InputBox("Recurso (ej: deploy/miapp)", "kubectl wait").Value
    if !target
        return
    cond := InputBox("Condición (ej: condition=available)", "kubectl wait").Value
    if !cond
        cond := "condition=available"
    timeout := InputBox("Timeout (ej: 60s)", "kubectl wait").Value
    if !timeout
        timeout := "60s"
    SendInput("kubectl wait --for=" . cond . " " . target . " --timeout=" . timeout . "{Enter}")
}
K8sKustomizeApply(*) {
    dir := DirSelect("", 3, "Selecciona directorio kustomize")
    if !dir
        return
    ; Opción 1: build y mostrar
    opt := MsgBox("¿Aplicar (Yes) o solo ver build (No)?", "kustomize", "YesNoCancel")
    if (opt = "Cancel")
        return
    if (opt = "No")
        SendInput("kubectl kustomize '`"' . dir . '`"'{Enter}")
    else
        SendInput("kubectl kustomize '`"' . dir . '`"' | kubectl apply -f -{Enter}")
}

; --- SETTINGS ---
K8sLabel(*) {
    target := InputBox("Recurso (ej: deploy/miapp)", "kubectl label").Value
    if !target
        return
    kv := InputBox("label key=value (ej: tier=backend)", "kubectl label").Value
    if kv
        SendInput("kubectl label " . target . " " . kv . " --overwrite{Enter}")
}
K8sAnnotate(*) {
    target := InputBox("Recurso (ej: deploy/miapp)", "kubectl annotate").Value
    if !target
        return
    kv := InputBox("annotation key=value (ej: owner=devops)", "kubectl annotate").Value
    if kv
        SendInput("kubectl annotate " . target . " " . kv . " --overwrite{Enter}")
}
K8sCompletion(*) {
    shell := InputBox("Shell (bash|zsh|fish|powershell)", "kubectl completion").Value
    if !shell
        return
    SendInput("kubectl completion " . shell . "{Enter}")
}

; --- CONFIG (ya tenías) ---
K8sSwitchContext(*) {
    result := InputBox("Nombre del Contexto:", "Cambiar Contexto")
    if result.Value
        SendInput("kubectl config use-context " . result.Value . "{Enter}")
}
K8sSwitchNamespace(*) {
    result := InputBox("Nombre del Namespace:", "Cambiar Namespace")
    if result.Value
        SendInput("kubectl config set-context --current --namespace=" . result.Value . "{Enter}")
}

; --- EXISTENTES / REUTILIZADAS ---
K8sDescribeResource(*) {
    resourceType := InputBox("Tipo (pod, svc, deploy, etc.)", "Describir Recurso")
    if !resourceType.Value
        return
    resourceName := InputBox("Nombre del Recurso '" . resourceType.Value . "':", "Describir Recurso")
    if resourceName.Value
        SendInput("kubectl describe " . resourceType.Value . " " . resourceName.Value . "{Enter}")
}
K8sDeleteResource(*) {
    resourceType := InputBox("Tipo (pod, svc, deploy, etc.)", "Eliminar Recurso")
    if !resourceType.Value
        return
    resourceName := InputBox("Nombre del Recurso a ELIMINAR:", "Eliminar Recurso")
    if resourceName.Value {
        response := MsgBox("¿Seguro que quieres eliminar '" . resourceName.Value . "' (" . resourceType.Value . ")?", "Confirmación", "YesNo")
        if response = "Yes"
            SendInput("kubectl delete " . resourceType.Value . " " . resourceName.Value . "{Enter}")
    }
}

; =========================
; Funciones GET
; =========================

K8sGetByLabel(*) {
    typ := InputBox("Tipo(s) (ej: pods | deploy | rc,svc)", "-l selector").Value
    if !typ
        return
    sel := InputBox("Label selector (ej: app=web, tier in (fe,be))", "-l").Value
    ns  := InputBox("Namespace (opcional)", "-n").Value
    cmd := "kubectl get " . typ . " -l " . '`"' . sel . '`"'
    if ns
        cmd .= " -n " . ns
    SendInput(cmd . "{Enter}")
}

K8sGetByField(*) {
    typ := InputBox("Tipo (ej: pods)", "--field-selector").Value
    if !typ
        return
    fs  := InputBox("Field selector (ej: status.phase=Running)", "--field-selector").Value
    ns  := InputBox("Namespace (opcional)", "-n").Value
    cmd := "kubectl get " . typ . " --field-selector " . '`"' . fs . '`"'
    if ns
        cmd .= " -n " . ns
    SendInput(cmd . "{Enter}")
}

K8sGetInNamespace(*) {
    typ := InputBox("Tipo (ej: pods, deploy, svc)", "-n namespace").Value
    if !typ
        return
    ns := InputBox("Namespace", "-n").Value
    wide := MsgBox("¿Usar -o wide?", "Salida", "YesNo")
    cmd := "kubectl get " . typ . " -n " . ns
    if (wide = "Yes")
        cmd .= " -o wide"
    SendInput(cmd . "{Enter}")
}

K8sGetOutputFormat(*) {
    typ := InputBox("Tipo y/o nombre (ej: pods | pod/mipod)", "-o json|yaml").Value
    if !typ
        return
    fmt := InputBox("Formato (json | yaml | name)", "-o").Value
    if !fmt
        fmt := "json"
    SendInput("kubectl get " . typ . " -o " . fmt . "{Enter}")
}

K8sGetJsonPath(*) {
    typ := InputBox("Tipo/nombre (ej: pod/mipod)", "jsonpath").Value
    if !typ
        return
    jp := InputBox("JSONPath (ej: {.status.phase})", "jsonpath").Value
    if !jp
        return
    SendText("kubectl get " . typ . " -o jsonpath='" . jp . "'")
    Send("{Enter}")
}

K8sGetTemplate(*) {
    typ := InputBox("Tipo/nombre (ej: pod/mipod)", "template").Value
    if !typ
        return
    tpl := InputBox("Go template (ej: {{.status.phase}})", "--template").Value
    if !tpl
        return
    ; Para evitar conflictos con llaves en Send:
    SendText("kubectl get " . typ . " -o template --template=" . "'" . tpl . "'")
    Send("{Enter}")
}

K8sGetCustomColumns(*) {
    typ := InputBox("Tipo/nombre (ej: pods | pod/test-pod)", "custom-columns").Value
    if !typ
        return
    def := "CONTAINER:.spec.containers[0].name,IMAGE:.spec.containers[0].image"
    cols := InputBox("Columnas (ej: " . def . ")", "custom-columns", def).Value
    SendInput("kubectl get " . typ . " -o custom-columns=" . '`"' . cols . '`"' . "{Enter}")
}

K8sGetMultiple(*) {
    list := InputBox("Tipos/nombres (ej: rc,services | rc/web svc/frontend pods/web-123)", "múltiples").Value
    if list
        SendInput("kubectl get " . list . "{Enter}")
}

K8sGetFromFile(*) {
    path := FileSelect("*.yaml; *.yml; *.json; *.*", "Selecciona archivo/URL para -f")
    if path
        SendInput("kubectl get -f '`"' . path . '`"' -o json{Enter}")
}

K8sGetKustomize(*) {
    dir := DirSelect("", 3, "Directorio con kustomization.yaml")
    if dir
        SendInput("kubectl get -k '`"' . dir . '`"' -o yaml{Enter}")
}

K8sGetSubresourceStatus(*) {
    pod := InputBox("Pod (nombre) (ej: web-pod-13je7)", "--subresource status").Value
    if pod
        SendInput("kubectl get pod " . pod . " --subresource status -o json{Enter}")
}

K8sGetSortBy(*) {
    typ := InputBox("Tipo (ej: pods, deploy)", "--sort-by").Value
    if !typ
        return
    field := InputBox("JSONPath para ordenar (ej: {.metadata.name})", "--sort-by").Value
    if !field
        return
    SendText("kubectl get " . typ . " --sort-by='" . field . "'")
    Send("{Enter}")
}

K8sGetWatch(*) {
    typ := InputBox("Tipo (ej: pods | svc)", "-w").Value
    if !typ
        return
    ns := InputBox("Namespace (opcional)", "-n").Value
    cmd := "kubectl get " . typ . " -w"
    if ns
        cmd .= " -n " . ns
    SendInput(cmd . "{Enter}")
}

K8sGetWatchOnly(*) {
    typ := InputBox("Tipo (ej: pods | deploy)", "--watch-only").Value
    if !typ
        return
    ns := InputBox("Namespace (opcional)", "-n").Value
    cmd := "kubectl get " . typ . " --watch-only"
    if ns
        cmd .= " -n " . ns
    SendInput(cmd . "{Enter}")
}

K8sGetLabelsToggles(*) {
    typ := InputBox("Tipo (ej: pods, deploy, svc)", "--show-labels / -L").Value
    if !typ
        return
    show := MsgBox("¿Mostrar etiquetas? (--show-labels)", "Etiquetas", "YesNo")
    labcols := InputBox("Label columns (csv, ej: app,version) (opcional)", "-L").Value
    nohead := MsgBox("¿Sin headers? (--no-headers)", "Headers", "YesNo")
    cmd := "kubectl get " . typ
    if (show = "Yes")
        cmd .= " --show-labels"
    if labcols
        cmd .= " -L " . labcols
    if (nohead = "Yes")
        cmd .= " --no-headers"
    SendInput(cmd . "{Enter}")
}

K8sGetApiGroupVersionJson(*) {
    res := InputBox("Recurso con grupo/versión (ej: deployments.v1.apps)", "api group/version").Value
    if res
        SendInput("kubectl get " . res . " -o json{Enter}")
}
