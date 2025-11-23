#Requires AutoHotkey v2.0

PostgresqlConfig(*) {
    version := InputBox("PostgreSQL version (e.g., 16):", "PostgreSQL Config", "", "16")
    if !version.Value
        return

    cluster := InputBox("Cluster/directory name (e.g., main):", "PostgreSQL Config", "", "main")
    if !cluster.Value
        return

    choice := MsgBox(
        "Yes: open postgresql.conf`nNo: open pg_hba.conf`nCancel: list the directory",
        "PostgreSQL Config",
        "YesNoCancel"
    )

    targetDir := "/etc/postgresql/" . version.Value . "/" . cluster.Value . "/"
    if (choice = "Cancel") {
        SendInput("cd " . targetDir . "{Enter}")
        SendInput("ls -ltr{Enter}")
        return
    }

    file := (choice = "Yes") ? "postgresql.conf" : "pg_hba.conf"
    SendInput("sudo nano " . targetDir . file . "{Enter}")
}

PostgresqlService(action, *) {
    action := StrLower(action)
    if (action = "status")
        cmd := "sudo systemctl status postgresql --no-pager"
    else
        cmd := "sudo systemctl " . action . " postgresql"
    SendInput(cmd . "{Enter}")
}

PostgresqlShowVersion(*) {
    SendInput("psql --version{Enter}")
    SendInput("sudo -u postgres psql -c 'SELECT version();'{Enter}")
}

PostgresqlListDatabases(*) {
    SendInput("sudo -u postgres psql -c '\l'{Enter}")
}

PostgresqlListRoles(*) {
    SendInput("sudo -u postgres psql -c '\du'{Enter}")
}

PostgresqlListExtensions(*) {
    db := InputBox("Database (default postgres):", "\dx", "", "postgres")
    if !db.Value
        return
    SendInput("sudo -u postgres psql -d " . db.Value . " -c '\dx'{Enter}")
}

PostgresqlRunQuery(*) {
    query := InputBox("SQL query (runs with psql -c):", "psql -c")
    if !query.Value
        return

    db := InputBox("Target database:", "psql -c", "", "postgres")
    user := InputBox("System user (sudo -u):", "psql -c", "", "postgres")

    dbName := db.Value ? db.Value : "postgres"
    runAs := user.Value ? user.Value : "postgres"
    cmd := PostgresqlPsqlCommand(query.Value, dbName, runAs)
    SendInput(cmd . "{Enter}")
}

PostgresqlCreateDatabase(*) {
    name := InputBox("Database name:", "createdb")
    if !name.Value
        return

    owner := InputBox("Owner (-O) (optional):", "createdb")
    encoding := InputBox("Encoding (-E) (optional):", "createdb")
    template := InputBox("Template (-T) (optional):", "createdb")

    cmd := "sudo -u postgres createdb " . name.Value
    if owner.Value
        cmd .= " -O " . owner.Value
    if encoding.Value
        cmd .= " -E " . encoding.Value
    if template.Value
        cmd .= " -T " . template.Value
    SendInput(cmd . "{Enter}")
}

PostgresqlDropDatabase(*) {
    name := InputBox("Database to drop:", "dropdb")
    if !name.Value
        return

    confirm := MsgBox("Permanently drop '" . name.Value . "'?", "dropdb", "YesNo")
    if (confirm = "Yes")
        SendInput("sudo -u postgres dropdb " . name.Value . "{Enter}")
}

PostgresqlCreateRole(*) {
    role := InputBox("Role / user name:", "createuser")
    if !role.Value
        return

    loginChoice := MsgBox("Allow LOGIN? Yes=allow, No=--no-login", "createuser", "YesNoCancel")
    if (loginChoice = "Cancel")
        return

    superChoice := MsgBox("Superuser role? Yes=-s, No=-S", "createuser", "YesNoCancel")
    if (superChoice = "Cancel")
        return

    passChoice := MsgBox("Prompt for password now (-P)?", "createuser", "YesNoCancel")
    if (passChoice = "Cancel")
        return

    cmd := "sudo -u postgres createuser "
    if (loginChoice = "No")
        cmd .= "--no-login "
    if (superChoice = "Yes")
        cmd .= "-s "
    else
        cmd .= "-S "
    if (passChoice = "Yes")
        cmd .= "-P "

    cmd .= role.Value
    SendInput(cmd . "{Enter}")
}

PostgresqlDropRole(*) {
    role := InputBox("Role / user to drop:", "dropuser")
    if !role.Value
        return

    confirm := MsgBox("Permanently drop role '" . role.Value . "'?", "dropuser", "YesNo")
    if (confirm = "Yes")
        SendInput("sudo -u postgres dropuser " . role.Value . "{Enter}")
}

PostgresqlResetPassword(*) {
    role := InputBox("Role / user:", "ALTER ROLE ... PASSWORD")
    if !role.Value
        return

    newPass := InputBox("New password:", "ALTER ROLE ... PASSWORD")
    if !newPass.Value
        return

    quoted := PostgresqlEscapeSingleQuotes(newPass.Value)
    sql := "ALTER ROLE " . role.Value . " WITH PASSWORD '" . quoted . "';"
    SendInput(PostgresqlPsqlCommand(sql) . "{Enter}")
}

PostgresqlGrantPrivileges(*) {
    role := InputBox("Target role:", "GRANT")
    if !role.Value
        return

    db := InputBox("Database:", "GRANT")
    if !db.Value
        return

    privileges := InputBox("Privileges (e.g., ALL PRIVILEGES, CONNECT):", "GRANT", "", "ALL PRIVILEGES")
    if !privileges.Value
        return

    sql := "GRANT " . privileges.Value . " ON DATABASE " . db.Value . " TO " . role.Value . ";"
    SendInput(PostgresqlPsqlCommand(sql) . "{Enter}")
}

PostgresqlVacuumAnalyze(*) {
    db := InputBox("Database to vacuum:", "vacuumdb", "", "postgres")
    if !db.Value
        return

    fullChoice := MsgBox("Run VACUUM FULL?", "vacuumdb", "YesNoCancel")
    if (fullChoice = "Cancel")
        return

    analyzeChoice := MsgBox("Include ANALYZE?", "vacuumdb", "YesNoCancel")
    if (analyzeChoice = "Cancel")
        return

    jobs := InputBox("Parallel jobs (-j) (optional):", "vacuumdb")

    cmd := "sudo -u postgres vacuumdb "
    if (fullChoice = "Yes")
        cmd .= "--full "
    if (analyzeChoice = "Yes")
        cmd .= "--analyze "
    if jobs.Value
        cmd .= "-j " . jobs.Value . " "
    cmd .= db.Value
    SendInput(cmd . "{Enter}")
}

PostgresqlReindexDatabase(*) {
    db := InputBox("Database to reindex:", "reindexdb", "", "postgres")
    if !db.Value
        return

    cmd := "sudo -u postgres reindexdb -d " . db.Value
    SendInput(cmd . "{Enter}")
}

PostgresqlShowActivity(*) {
    query := "SELECT pid, usename, datname, state, wait_event_type, wait_event, now()-query_start AS age, left(query, 80) AS query FROM pg_stat_activity ORDER BY query_start DESC LIMIT 15;"
    SendInput(PostgresqlPsqlCommand(query) . "{Enter}")
}

PostgresqlConnectionsByDb(*) {
    query := "SELECT datname, count(*) AS active_sessions FROM pg_stat_activity WHERE datname IS NOT NULL GROUP BY datname ORDER BY active_sessions DESC;"
    SendInput(PostgresqlPsqlCommand(query) . "{Enter}")
}

PostgresqlTerminateBackend(*) {
    pid := InputBox("Backend PID to terminate:", "pg_terminate_backend")
    if !pid.Value
        return

    confirm := MsgBox("Terminate backend PID " . pid.Value . "?", "pg_terminate_backend", "YesNo")
    if (confirm = "Yes") {
        sql := "SELECT pg_terminate_backend(" . pid.Value . ");"
        SendInput(PostgresqlPsqlCommand(sql) . "{Enter}")
    }
}

PostgresqlLogs(*) {
    unit := InputBox("systemd unit (e.g., postgresql@16-main):", "Service Logs", "", "postgresql")
    if !unit.Value
        return

    since := InputBox("Value for --since (e.g., 15m) (optional):", "Service Logs")
    cmd := "sudo journalctl -fu " . unit.Value
    if (since.Value)
        cmd .= " --since " . since.Value
    SendInput(cmd . "{Enter}")
}

PostgresqlPsqlShell(*) {
    db := InputBox("Target database (default postgres):", "Interactive psql", "", "postgres")
    user := InputBox("System user (sudo -u) (default postgres):", "Interactive psql", "", "postgres")
    extra := InputBox("Extra arguments for psql (optional):", "Interactive psql")

    dbName := db.Value ? db.Value : "postgres"
    runAs := user.Value ? user.Value : "postgres"

    cmd := "sudo -u " . runAs . " psql"
    if (dbName)
        cmd .= " -d " . dbName
    if (extra.Value)
        cmd .= " " . extra.Value
    SendInput(cmd . "{Enter}")
}

PostgresqlPgDump(*) {
    db := InputBox("Database to back up:", "pg_dump", "", "postgres")
    if !db.Value
        return

    defaultFile := "~/backups/" . db.Value . ".dump"
    dest := InputBox("Destination file (-f):", "pg_dump", "", defaultFile)
    if !dest.Value
        return

    format := InputBox("Format (custom|plain|directory):", "pg_dump", "", "custom")
    jobs := InputBox("Parallel jobs (-j) (optional):", "pg_dump")

    fmt := StrLower(format.Value)
    cmd := "sudo -u postgres pg_dump "
    if (fmt = "plain")
        cmd .= "-Fp "
    else if (fmt = "directory")
        cmd .= "-Fd "
    else
        cmd .= "-Fc "

    if jobs.Value
        cmd .= "-j " . jobs.Value . " "

    cmd .= "-d " . db.Value . " -f '" . dest.Value . "'"
    SendInput(cmd . "{Enter}")
}

PostgresqlDumpAll(*) {
    dest := InputBox("Destination file (pg_dumpall > file):", "pg_dumpall", "", "~/backups/all-databases.sql")
    if !dest.Value
        return

    cmd := "sudo -u postgres pg_dumpall > '" . dest.Value . "'"
    SendInput(cmd . "{Enter}")
}

PostgresqlPgRestore(*) {
    file := InputBox("Dump/TAR/DIR file:", "pg_restore")
    if !file.Value
        return

    db := InputBox("Target database (-d):", "pg_restore", "", "postgres")
    if !db.Value
        return

    cleanChoice := MsgBox("Clean objects before restoring? (Yes=--clean --if-exists)", "pg_restore", "YesNoCancel")
    if (cleanChoice = "Cancel")
        return

    jobs := InputBox("Parallel jobs (-j) (optional):", "pg_restore")

    cmd := "sudo -u postgres pg_restore "
    if (cleanChoice = "Yes")
        cmd .= "--clean --if-exists "
    if jobs.Value
        cmd .= "-j " . jobs.Value . " "
    cmd .= "-d " . db.Value . " '" . file.Value . "'"
    SendInput(cmd . "{Enter}")
}

PostgresqlPsqlCommand(sql, db := "", runAs := "postgres") {
    escaped := PostgresqlEscapeDoubleQuotes(sql)
    cmd := "sudo -u " . runAs . " psql"
    if db
        cmd .= " -d " . db
    quote := Chr(34)
    cmd .= " -c " . quote . escaped . quote
    return cmd
}

PostgresqlEscapeDoubleQuotes(text) {
    return StrReplace(text, Chr(34), Chr(92) . Chr(34))
}

PostgresqlEscapeSingleQuotes(text) {
    return StrReplace(text, "'", "''")
}
