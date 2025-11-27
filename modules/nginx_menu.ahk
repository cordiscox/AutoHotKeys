GetNginxMenu() {
    nginxMenu := Menu()
    quickMenu := Menu()
    serviceMenu := Menu()
    logsMenu := Menu()
    configMenu := Menu()
    sitesMenu := Menu()
    pathsMenu := Menu()

    ; ---------- Atajos Rápidos ----------
    quickMenu.Add("Estado (systemctl status)", NginxService.Bind("status"))
    quickMenu.Add("Recargar (reload)", NginxService.Bind("reload"))
    quickMenu.Add("Reiniciar (restart)", NginxService.Bind("restart"))
    quickMenu.Add("Probar config (nginx -t)", NginxTestConfig)
    quickMenu.Add("Test + reload", NginxTestAndReload)
    quickMenu.Add("-", (*) => "")
    quickMenu.Add("Procesos Nginx (ps aux)", (*) => SendInput("ps aux | grep '[n]ginx'{Enter}"))
    quickMenu.Add("Sockets Nginx (ss -tulnp)", (*) => SendInput("sudo ss -tulnp | grep nginx{Enter}"))

    ; ---------- Servicio ----------
    serviceMenu.Add("Status", NginxService.Bind("status"))
    serviceMenu.Add("Start", NginxService.Bind("start"))
    serviceMenu.Add("Stop", NginxService.Bind("stop"))
    serviceMenu.Add("Restart", NginxService.Bind("restart"))
    serviceMenu.Add("Reload", NginxService.Bind("reload"))
    serviceMenu.Add("-", (*) => "")
    serviceMenu.Add("Enable at boot", NginxService.Bind("enable"))
    serviceMenu.Add("Disable at boot", NginxService.Bind("disable"))
    serviceMenu.Add("-", (*) => "")
    serviceMenu.Add("Ver unit file (systemctl cat)", (*) => SendInput("systemctl cat nginx{Enter}"))

    ; ---------- Logs ----------
    logsMenu.Add("Tail access.log", (*) => NginxTailLog("access"))
    logsMenu.Add("Tail error.log", (*) => NginxTailLog("error"))
    logsMenu.Add("Tail log custom...", NginxTailCustom)
    logsMenu.Add("-", (*) => "")
    logsMenu.Add("Últimas 200 líneas access.log", (*) => NginxShowLogLast("access"))
    logsMenu.Add("Últimas 200 líneas error.log", (*) => NginxShowLogLast("error"))

    ; ---------- Configuración ----------
    configMenu.Add("Editar nginx.conf (nano)", NginxEditMainConfig)
    configMenu.Add("Listar /etc/nginx/conf.d", (*) => SendInput("ls -l /etc/nginx/conf.d{Enter}"))
    configMenu.Add("Listar sites-available", (*) => NginxListSites("available"))
    configMenu.Add("Listar sites-enabled", (*) => NginxListSites("enabled"))
    configMenu.Add("Editar site en sites-available...", NginxEditSite)
    configMenu.Add("Test config (nginx -t)", NginxTestConfig)
    configMenu.Add("Test + reload", NginxTestAndReload)

    ; ---------- Sitios ----------
    sitesMenu.Add("Crear server block básico...", NginxCreateServerBlock)
    sitesMenu.Add("Habilitar sitio (ln -sfn)", (*) => NginxEnableSite())
    sitesMenu.Add("Deshabilitar sitio (rm link)", (*) => NginxDisableSite())
    sitesMenu.Add("-", (*) => "")
    sitesMenu.Add("Reload tras cambios", NginxTestAndReload)

    ; ---------- Rutas comunes ----------
    pathsMenu.Add("cd logs Nginx", NginxGoToLogsDir)
    pathsMenu.Add("cd html (Ubuntu/Debian)", (*) => NginxGoToHtmlRoot("ubuntu"))
    pathsMenu.Add("cd html (RHEL/CentOS)", (*) => NginxGoToHtmlRoot("rhel"))

    ; ---------- Ensamblar menú raíz ----------
    nginxMenu.Add("⚡ Atajos rápidos", quickMenu)
    nginxMenu.Add("-", (*) => "")
    nginxMenu.Add("Servicio (systemd)", serviceMenu)
    nginxMenu.Add("Logs", logsMenu)
    nginxMenu.Add("Config y archivos", configMenu)
    nginxMenu.Add("Sitios (sites-available/enabled)", sitesMenu)
    nginxMenu.Add("Rutas comunes", pathsMenu)

    return nginxMenu
}
