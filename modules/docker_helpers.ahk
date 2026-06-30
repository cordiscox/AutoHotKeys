ManageContainer(action) {
    result := InputBox("ID o Nombre del Contenedor:", "Docker " . action)
    if result.Value
        SendInput("docker " . action . " " . result.Value . "{Enter}")
}

DockerExec(*) {
    result := InputBox("ID o Nombre del Contenedor:", "Docker Exec")
    if result.Value
        SendInput("docker exec -it " . result.Value . " /bin/bash{Enter}")
}

DockerLogs(*) {
    result := InputBox("ID o Nombre del Contenedor:", "Docker Logs")
    if result.Value
        SendInput("docker logs -f " . result.Value . "{Enter}")
}

InspectResource(resourceType) {
    result := InputBox("ID o Nombre del " . resourceType . ":", "Docker Inspect")
    if result.Value
        SendInput("docker inspect " . result.Value . "{Enter}")
}

RemoveContainer(*) {
    result := InputBox("ID o Nombre del Contenedor a ELIMINAR:", "Eliminar Contenedor")
    if result.Value {
        response := MsgBox("¿Eliminar el contenedor '" . result.Value . "'?", "Confirmación", "YesNo")
        if response = "Yes"
            SendInput("docker rm " . result.Value . "{Enter}")
    }
}

RemoveImage(*) {
    result := InputBox("ID o Nombre de la Imagen a ELIMINAR:", "Eliminar Imagen")
    if result.Value {
        response := MsgBox("¿Eliminar la imagen '" . result.Value . "'?", "Confirmación", "YesNo")
        if response = "Yes"
            SendInput("docker rmi " . result.Value . "{Enter}")
    }
}

DockerComposeLogs(*) {
    result := InputBox("Nombre del Servicio (opcional):", "Docker Compose Logs")
    SendInput("docker compose logs -f " . result.Value . "{Enter}")
}

DockerComposeUp(*) {
    result := InputBox("Nombre del archivo Compose (por defecto: docker-compose.yml):", "Docker Compose Up",, "docker-compose.yml")
    if result.Result = "Cancel"
        return
    filename := (result.Value = "") ? "docker-compose.yml" : result.Value
    SendInput("docker compose -f " . filename . " up -d{Enter}")
}

DockerPostgresQuery(*) {
    container := InputBox("Contenedor Postgres (por defecto: postgres):", "Docker Postgres Query",, "postgres")
    if container.Result = "Cancel"
        return
    containerName := (container.Value = "") ? "postgres" : container.Value

    dbUser := InputBox("Usuario DB (por defecto: postgres):", "Docker Postgres Query",, "postgres")
    if dbUser.Result = "Cancel"
        return
    dbUserName := (dbUser.Value = "") ? "postgres" : dbUser.Value

    dbName := InputBox("Nombre DB (por defecto: postgres):", "Docker Postgres Query",, "postgres")
    if dbName.Result = "Cancel"
        return
    dbNameValue := (dbName.Value = "") ? "postgres" : dbName.Value

    query := InputBox("Consulta/Comando SQL (por defecto: \dt):", "Docker Postgres Query",, "\dt")
    if query.Result = "Cancel"
        return
    queryValue := (query.Value = "") ? "\dt" : query.Value

    SendInput("docker exec -it " . containerName . " psql -U " . dbUserName . " " . dbNameValue . " -c `"" . queryValue . "`"{Enter}")
}