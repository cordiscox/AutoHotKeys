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
    SendInput("docker-compose logs -f " . result.Value . "{Enter}")
}