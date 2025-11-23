GetMinikubeMenu() {
    m := Menu()

    ; Submenús
    mQuick := Menu()
    mBasic := Menu()
    mImages := Menu()
    mCfg := Menu()
    mNet := Menu()
    mAdv := Menu()
    mTrouble := Menu()
    mOther := Menu()

    ; ---------- Atajos Rápidos ----------
    mQuick.Add("status (perfil actual)", (*) => SendInput("minikube status{Enter}"))
    mQuick.Add("dashboard", (*) => SendInput("minikube dashboard{Enter}"))
    mQuick.Add("ip", (*) => SendInput("minikube ip{Enter}"))
    mQuick.Add("-", (*) => "")
    mQuick.Add("version", (*) => SendInput("minikube version{Enter}"))
    mQuick.Add("update-check", (*) => SendInput("minikube update-check{Enter}"))

    ; ---------- Basic Commands ----------
    mBasic.Add("start (con parámetros)", MkStart)
    mBasic.Add("status (-p ...)", MkStatus)
    mBasic.Add("stop (-p ...)", MkStop)
    mBasic.Add("delete (-p ...)", MkDelete)
    mBasic.Add("dashboard", (*) => SendInput("minikube dashboard{Enter}"))
    mBasic.Add("pause (-p ...)", MkPause)
    mBasic.Add("unpause (-p ...)", MkUnpause)

    ; ---------- Images Commands ----------
    mImages.Add("docker-env (configurar shell)", MkDockerEnv)
    mImages.Add("podman-env (configurar shell)", MkPodmanEnv)
    mImages.Add("-", (*) => "")
    mImages.Add("cache add (imagen)", MkCacheAdd)
    mImages.Add("cache delete (imagen)", MkCacheDel)
    mImages.Add("cache list", (*) => SendInput("minikube cache list{Enter}"))
    mImages.Add("-", (*) => "")
    mImages.Add("image ls", (*) => SendInput("minikube image ls{Enter}"))
    mImages.Add("image build (dir o Dockerfile)", MkImageBuild)
    mImages.Add("image load (tar o imagen local)", MkImageLoad)
    mImages.Add("image rm (imagen)", MkImageRm)

    ; ---------- Config & Management ----------
    mCfg.Add("addons list", (*) => SendInput("minikube addons list{Enter}"))
    mCfg.Add("addons enable (ej: ingress)", MkAddonEnable)
    mCfg.Add("addons disable (ej: ingress)", MkAddonDisable)
    mCfg.Add("-", (*) => "")
    mCfg.Add("config view", (*) => SendInput("minikube config view{Enter}"))
    mCfg.Add("config set (clave=valor)", MkConfigSet)
    mCfg.Add("config unset (clave)", MkConfigUnset)
    mCfg.Add("-", (*) => "")
    mCfg.Add("profile list", (*) => SendInput("minikube profile list{Enter}"))
    mCfg.Add("profile set (cambiar perfil)", MkProfileSet)
    mCfg.Add("update-context (-p ...)", MkUpdateContext)

    ; ---------- Networking & Connectivity ----------
    mNet.Add("service URL (-n ns)", MkServiceUrl)
    mNet.Add("tunnel (LB) *admin*", (*) => SendInput("minikube tunnel{Enter}"))

    ; ---------- Advanced ----------
    mAdv.Add("mount dir → /mnt (debug)", MkMount)
    mAdv.Add("ssh (debug)", MkSSH)
    mAdv.Add("kubectl (embebido)", (*) => SendInput("minikube kubectl -- get pods -A{Enter}"))
    mAdv.Add("node add/remove/list", MkNodeCmd)
    mAdv.Add("cp (host→minikube)", MkCpInto)

    ; ---------- Troubleshooting ----------
    mTrouble.Add("ssh-key (ruta clave nodo)", MkSSHKey)
    mTrouble.Add("ssh-host (host key nodo)", MkSSHHost)
    mTrouble.Add("ip (de nodo)", MkIP)
    mTrouble.Add("logs (cluster local)", MkLogs)
    mTrouble.Add("options (global flags)", (*) => SendInput("minikube options{Enter}"))

    ; ---------- Other ----------
    mOther.Add("completion (bash|zsh|pwsh)", MkCompletion)
    mOther.Add("license (deps → dir)", MkLicense)

    ; ---------- Ensamblar menú raíz ----------
    m.Add("⚡ Atajos rápidos", mQuick)
    m.Add("-", (*) => "")
    m.Add("Basic", mBasic)
    m.Add("Images", mImages)
    m.Add("Config & Management", mCfg)
    m.Add("Networking", mNet)
    m.Add("Advanced", mAdv)
    m.Add("Troubleshooting", mTrouble)
    m.Add("Other", mOther)

    return m
}