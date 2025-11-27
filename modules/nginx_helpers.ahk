#Requires AutoHotkey v2.0

NginxService(action, *) {
    action := StrLower(action)
    cmd := "sudo systemctl "
    if (action = "status")
        cmd .= "status nginx --no-pager"
    else
        cmd .= action . " nginx"
    SendInput(cmd . "{Enter}")
}

NginxTestConfig(*) {
    SendInput("sudo nginx -t{Enter}")
}

NginxTestAndReload(*) {
    SendInput("sudo nginx -t && sudo systemctl reload nginx{Enter}")
}

NginxTailLog(type := "access", *) {
    path := NginxDefaultLogPath(type)
    result := InputBox("Ruta del log a seguir (-f):", "Nginx " . type . " log", "", path)
    if result.Value
        SendInput("tail -f " . result.Value . "{Enter}")
}

NginxTailCustom(*) {
    defaultPath := NginxDefaultLogPath("access")
    result := InputBox("Ruta de log (pattern o archivo):", "Nginx tail custom", "", defaultPath)
    if result.Value
        SendInput("tail -f " . result.Value . "{Enter}")
}

NginxShowLogLast(type := "access", lines := "200", *) {
    path := NginxDefaultLogPath(type)
    result := InputBox("Archivo de log:", "tail -n " . lines, "", path)
    if result.Value
        SendInput("tail -n " . lines . " " . result.Value . "{Enter}")
}

NginxEditMainConfig(*) {
    SendInput("sudo nano /etc/nginx/nginx.conf{Enter}")
}

NginxListSites(target := "available", *) {
    dir := "/etc/nginx/sites-" . target
    SendInput("ls -l " . dir . "{Enter}")
}

NginxEditSite(siteName := "", *) {
    site := siteName ? siteName : InputBox("Nombre del site (archivo en sites-available):", "Editar site").Value
    if site
        SendInput("sudo nano /etc/nginx/sites-available/" . site . "{Enter}")
}

NginxEnableSite(siteName := "", *) {
    site := siteName ? siteName : InputBox("Site a habilitar (sites-available -> enabled):", "Habilitar site").Value
    if !site
        return
    SendInput("sudo ln -sfn /etc/nginx/sites-available/" . site . " /etc/nginx/sites-enabled/" . site . "{Enter}")
    if (MsgBox("¿Probar config y recargar ahora?", "Nginx reload", "YesNo") = "Yes")
        NginxTestAndReload()
}

NginxDisableSite(siteName := "", *) {
    site := siteName ? siteName : InputBox("Site a deshabilitar (rm sites-enabled):", "Deshabilitar site").Value
    if !site
        return
    SendInput("sudo rm /etc/nginx/sites-enabled/" . site . "{Enter}")
    if (MsgBox("¿Probar config y recargar ahora?", "Nginx reload", "YesNo") = "Yes")
        NginxTestAndReload()
}

NginxCreateServerBlock(*) {
    global MyConfig
    serverName := InputBox("server_name (ej: ejemplo.com www.ejemplo.com):", "Nuevo server block").Value
    if !serverName
        return
    fileNameDefault := StrSplit(serverName, " ")[1]
    fileName := InputBox("Nombre del archivo en sites-available:", "Nuevo server block", "", fileNameDefault).Value
    if !fileName
        return
    defaultRoot := MyConfig.nginx_html_ubu ? MyConfig.nginx_html_ubu : "/var/www/html/"
    rootPath := InputBox("root del sitio:", "Nuevo server block", "", defaultRoot).Value
    if !rootPath
        return
    listen := InputBox("Puerto listen:", "Nuevo server block", "", "80").Value
    if !listen
        listen := "80"
    indexFiles := InputBox("Archivos index:", "Nuevo server block", "", "index.html index.htm").Value
    if !indexFiles
        indexFiles := "index.html index.htm"

    config := "server {" . "`n    listen " . listen . ";" . "`n    server_name " . serverName . ";" . "`n    root " . rootPath . ";" . "`n    index " . indexFiles . ";" . "`n    access_log /var/log/nginx/" . fileName . "-access.log;" . "`n    error_log /var/log/nginx/" . fileName . "-error.log;" . "`n    location / {" . "`n        try_files $uri $uri/ =404;" . "`n    }" . "`n}"

    SendText("cat <<'EOF' | sudo tee /etc/nginx/sites-available/" . fileName)
    Send("{Enter}")
    SendText(config)
    Send("{Enter}")
    SendText("EOF")
    Send("{Enter}")

    if (MsgBox("¿Habilitar el sitio y recargar Nginx?", "Habilitar site", "YesNo") = "Yes") {
        NginxEnableSite(fileName)
    }
}

NginxGoToLogsDir(*) {
    global MyConfig
    dir := MyConfig.nginx_logs_dir ? MyConfig.nginx_logs_dir : "/var/log/nginx/"
    SendInput("cd " . dir . "{Enter}")
}

NginxGoToHtmlRoot(flavor := "ubuntu", *) {
    global MyConfig
    if (flavor = "rhel")
        dir := MyConfig.nginx_html_rhel ? MyConfig.nginx_html_rhel : "/usr/share/nginx/html/"
    else
        dir := MyConfig.nginx_html_ubu ? MyConfig.nginx_html_ubu : "/var/www/html/"
    SendInput("cd " . dir . "{Enter}")
}

NginxDefaultLogPath(type) {
    global MyConfig
    base := MyConfig.nginx_logs_dir ? MyConfig.nginx_logs_dir : "/var/log/nginx/"
    if (SubStr(base, -1) != "/")
        base .= "/"
    return base . type . ".log"
}
