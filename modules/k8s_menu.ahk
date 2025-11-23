; =========================
; Menú Kubernetes (kubectl)
; AutoHotkey v2
; =========================

GetK8sMenu() {
    k8sMenu := Menu()

    ; Submenús por categoría (según docs)
    mBasicBegin := Menu()
    mBasicInter := Menu()
    mDeploy := Menu()
    mCluster := Menu()
    mTrouble := Menu()
    mAdvanced := Menu()
    mSettings := Menu()
    mOther := Menu()
    mPods := Menu()
    mConfig := Menu()
    mQuick := Menu()
    mGet := Menu()

    ; ---------- Atajos Rápidos ----------
    mQuick.Add("Listar TODO (ns actual)", (*) => SendInput("kubectl get all --show-labels{Enter}"))
    mQuick.Add("Listar TODO (todos los ns)", (*) => SendInput("kubectl get all -A --show-labels{Enter}"))
    mQuick.Add("Listar Deployments (-o wide)", (*) => SendInput("kubectl get deploy -o wide{Enter}"))
    mQuick.Add("Listar Pods (-o wide)", (*) => SendInput("kubectl get pods -o wide{Enter}"))
    mQuick.Add("Listar Services", (*) => SendInput("kubectl get svc{Enter}"))
    mQuick.Add("-", (*) => "")
    mQuick.Add("Ayuda kubectl", (*) => SendInput("kubectl --help{Enter}"))
    mQuick.Add("Info del cluster", (*) => SendInput("kubectl cluster-info{Enter}"))
    mQuick.Add("-", (*) => "")
    mQuick.Add("Contexto actual", (*) => SendInput("kubectl config current-context{Enter}"))
    mQuick.Add("Namespace actual (minify)", (*) => SendInput("kubectl config view --minify -o jsonpath='{.contexts[0].context.namespace}'{Enter}"))

    ; ---------- Basic Commands (Beginner) ----------
    mBasicBegin.Add("create -f (archivo...)", K8sCreateFromFile)
    mBasicBegin.Add("expose (deploy→svc)", K8sExpose)
    mBasicBegin.Add("run (imagen→pod)", K8sRun)
    mBasicBegin.Add("set image (deploy)", K8sSetImage)
    mBasicBegin.Add("set env (deploy)", K8sSetEnv)

    ; ---------- Basic Commands (Intermediate) ----------
    mBasicInter.Add("explain recurso", K8sExplain)
    mBasicInter.Add("get", mGet)
    mBasicInter.Add("edit recurso", K8sEdit)
    mBasicInter.Add("delete recurso", K8sDeleteResource)

    ; ---------- Deploy Commands ----------
    mDeploy.Add("rollout status (deploy)", K8sRolloutStatus)
    mDeploy.Add("rollout history (deploy)", K8sRolloutHistory)
    mDeploy.Add("rollout undo (deploy)", K8sRolloutUndo)
    mDeploy.Add("rollout restart (deploy)", K8sRolloutRestart) ; (ya la tenías)
    mDeploy.Add("-", (*) => "")
    mDeploy.Add("scale (replicas)", K8sScale)
    mDeploy.Add("autoscale (HPA)", K8sAutoscale)

    ; ---------- Cluster Management ----------
    mCluster.Add("Nodes (-o wide)", (*) => SendInput("kubectl get nodes -o wide{Enter}"))
    mCluster.Add("top nodes", (*) => SendInput("kubectl top nodes{Enter}"))
    mCluster.Add("top pods (-A)", (*) => SendInput("kubectl top pods -A{Enter}"))
    mCluster.Add("-", (*) => "")
    mCluster.Add("cordon node", K8sCordon)
    mCluster.Add("uncordon node", K8sUncordon)
    mCluster.Add("drain node (force)", K8sDrain)
    mCluster.Add("-", (*) => "")
    mCluster.Add("taint node", K8sTaint)

    ; ---------- Troubleshooting / Debug ----------
    mTrouble.Add("describe recurso", K8sDescribeResource)
    mTrouble.Add("logs pod (-f)", K8sLogs)
    mTrouble.Add("attach a contenedor", K8sAttach)
    mTrouble.Add("exec en pod", K8sExec)
    mTrouble.Add("port-forward", K8sPortForward)
    mTrouble.Add("proxy API server", (*) => SendInput("kubectl proxy{Enter}"))
    mTrouble.Add("cp (copy files)", K8sCp)
    mTrouble.Add("auth can-i ...", K8sAuthCanI)
    mTrouble.Add("debug (ephemeral)", K8sDebug)
    mTrouble.Add("events (ordenados)", (*) => SendInput("kubectl get events -A --sort-by=.metadata.creationTimestamp{Enter}"))

    ; ---------- Advanced ----------
    mAdvanced.Add("diff -f (dry-run visual)", K8sDiffFile)
    mAdvanced.Add("apply -f (archivo)", K8sApplyManifest) ; (ya la tenías)
    mAdvanced.Add("patch (merge/json)", K8sPatch)
    mAdvanced.Add("replace -f (archivo)", K8sReplace)
    mAdvanced.Add("wait (condición)", K8sWait)
    mAdvanced.Add("kustomize (build | apply)", K8sKustomizeApply)

    ; ---------- Settings ----------
    mSettings.Add("label recurso (overwrite)", K8sLabel)
    mSettings.Add("annotate recurso (overwrite)", K8sAnnotate)
    mSettings.Add("completion (bash|zsh|pwsh)", K8sCompletion)

    ; ---------- Other ----------
    mOther.Add("api-resources", (*) => SendInput("kubectl api-resources{Enter}"))
    mOther.Add("api-versions", (*) => SendInput("kubectl api-versions{Enter}"))
    mOther.Add("config view", (*) => SendInput("kubectl config view{Enter}"))
    mOther.Add("plugin list", (*) => SendInput("kubectl plugin list{Enter}"))
    mOther.Add("version (short)", (*) => SendInput("kubectl version --short{Enter}"))

    ; ---------- Pods (tu bloque “Interacción con Pods”) ----------
    mPods.Add("Logs de Pod...", K8sLogs)
    mPods.Add("Exec en Pod...", K8sExec)
    mPods.Add("Attach...", K8sAttach)
    mPods.Add("Port-Forward...", K8sPortForward)
    mPods.Add("Copiar archivos (cp)...", K8sCp)
    mPods.Add("Debug Ephemeral...", K8sDebug)

    ; ---------- Config (tu bloque “Gestión de Configuración”) ----------
    mConfig.Add("Ver Config", (*) => SendInput("kubectl config view{Enter}"))
    mConfig.Add("Listar Contextos", (*) => SendInput("kubectl config get-contexts{Enter}"))
    mConfig.Add("Cambiar Contexto...", K8sSwitchContext)
    mConfig.Add("-", (*) => "")
    mConfig.Add("Ver Namespace actual", (*) => SendInput("kubectl config view --minify -o jsonpath='{.contexts[0].context.namespace}'{Enter}"))
    mConfig.Add("Cambiar Namespace...", K8sSwitchNamespace)

    ; ---------- Agregar todos al menú raíz ----------
    k8sMenu.Add("⚡ Atajos rápidos", mQuick)
    k8sMenu.Add("-", (*) => "")
    k8sMenu.Add("Basic (Beginner)", mBasicBegin)
    k8sMenu.Add("Basic (Intermediate)", mBasicInter)
    k8sMenu.Add("Deploy", mDeploy)
    k8sMenu.Add("Cluster Management", mCluster)
    k8sMenu.Add("Troubleshooting & Debug", mTrouble)
    k8sMenu.Add("Advanced", mAdvanced)
    k8sMenu.Add("Settings", mSettings)
    k8sMenu.Add("Other", mOther)
    k8sMenu.Add("-", (*) => "")
    k8sMenu.Add("Interacción con Pods", mPods)
    k8sMenu.Add("Gestión de Configuración", mConfig)

    ; ---------- Get Menu ----------
    mGet.Add("Pods (ns actual)", (*) => SendInput("kubectl get pods{Enter}"))
    mGet.Add("Pods (-o wide)", (*) => SendInput("kubectl get pods -o wide{Enter}"))
    mGet.Add("Pods (todos los ns)", (*) => SendInput("kubectl get pods -A{Enter}"))
    mGet.Add("Deployments (-o wide)", (*) => SendInput("kubectl get deploy -o wide{Enter}"))
    mGet.Add("Services", (*) => SendInput("kubectl get svc{Enter}"))
    mGet.Add("Nodes (-o wide)", (*) => SendInput("kubectl get nodes -o wide{Enter}"))
    mGet.Add("Events (ordenados por tiempo)", (*) => SendInput("kubectl get events -A --sort-by=.metadata.creationTimestamp{Enter}"))
    mGet.Add("-", (*) => "")
    mGet.Add("Por etiqueta (-l key=val)...", K8sGetByLabel)
    mGet.Add("Por campo (--field-selector)...", K8sGetByField)
    mGet.Add("En namespace (-n)...", K8sGetInNamespace)
    mGet.Add("-", (*) => "")
    mGet.Add("Salida JSON/YAML...", K8sGetOutputFormat)
    mGet.Add("JSONPath (p.ej. fase)...", K8sGetJsonPath)
    mGet.Add("Go Template (--template)...", K8sGetTemplate)
    mGet.Add("Custom Columns...", K8sGetCustomColumns)
    mGet.Add("-", (*) => "")
    mGet.Add("Múltiples tipos (rc,svc)...", K8sGetMultiple)
    mGet.Add("Desde archivo (-f)...", K8sGetFromFile)
    mGet.Add("Kustomize (-k dir)...", K8sGetKustomize)
    mGet.Add("Subresource status...", K8sGetSubresourceStatus)
    mGet.Add("Sort By (jsonpath)...", K8sGetSortBy)
    mGet.Add("Watch (-w)...", K8sGetWatch)
    mGet.Add("Watch only...", K8sGetWatchOnly)
    mGet.Add("-", (*) => "")
    mGet.Add("Mostrar labels / Label columns...", K8sGetLabelsToggles)
    mGet.Add("API group/version → JSON...", K8sGetApiGroupVersionJson)
    mGet.Add("get (custom)...", K8sGetCustom) ;

    return k8sMenu
}