GetDockerMenu() {
    dockerMenu := Menu()
    containerMenu := Menu()
    imageMenu := Menu()
    composeMenu := Menu()

    dockerMenu.Add("Listar Contenedores (ps -a)", (*) => SendInput("docker ps -a{Enter}"))
    dockerMenu.Add("Ver Stats en Vivo (stats)", (*) => SendInput("docker stats{Enter}"))
    dockerMenu.Add("-", (*) => "")

    containerMenu.Add("Iniciar Contenedor", (*) => ManageContainer("start"))
    containerMenu.Add("Detener Contenedor", (*) => ManageContainer("stop"))
    containerMenu.Add("Reiniciar Contenedor", (*) => ManageContainer("restart"))
    containerMenu.Add("Inspeccionar Contenedor", (*) => InspectResource("container"))
    containerMenu.Add("Logs de Contenedor", DockerLogs)
    containerMenu.Add("Exec en Contenedor", DockerExec)
    containerMenu.Add("Consulta Postgres (psql)...", DockerPostgresQuery)
    containerMenu.Add("-", (*) => "")
    containerMenu.Add("Eliminar Contenedor...", RemoveContainer)

    dockerMenu.Add("Gestión de Contenedores", containerMenu)

    imageMenu.Add("Listar Imágenes", (*) => SendInput("docker images{Enter}"))
    imageMenu.Add("Eliminar Imagen...", RemoveImage)
    imageMenu.Add("-", (*) => "")
    imageMenu.Add("Eliminar Imágenes sin usar (prune)", (*) => SendInput("docker image prune -f{Enter}"))
    dockerMenu.Add("Gestión de Imágenes", imageMenu)

    composeMenu.Add("Compose Up (-d)...", DockerComposeUp)
    composeMenu.Add("Compose Down", (*) => SendInput("docker compose down{Enter}"))
    composeMenu.Add("Compose Logs", DockerComposeLogs)
    composeMenu.Add("Compose Build", (*) => SendInput("docker compose build{Enter}"))
    dockerMenu.Add("Docker Compose", composeMenu)

    dockerMenu.Add("-", (*) => "")
    dockerMenu.Add("Limpiar Sistema Completo (prune -af)", (*) => SendInput("docker system prune -af{Enter}"))

    return dockerMenu
}