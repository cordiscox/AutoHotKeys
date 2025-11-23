; =================================================================
; == HELPER FUNCTIONS FOR THE LINUX MENU ==
; =================================================================
; --- Resource Usage Helpers ---
CheckDiskAndLargeFiles(*) {
    result := InputBox("Minimum usage percentage to search (e.g., 85):", "Find Disk 'Hogs'", "", "85")
    if !result.Value
        return
    ; This pipeline finds partitions that exceed the threshold,
    ; and for each one, lists the 10 largest files.
    ; Changed to '>=' to include the threshold value in the search.
    command := "df -h | awk 'NR>1 && $5 >= " . result.Value . " {print $6}' | xargs -I{{}{}} sudo find {{}{}} -type f -exec du -Sh {{}{}} \; 2>/dev/null | sort -rh | head -n 10"
    SendInput(command . "{Enter}")
}
ListLargeFiles(*) {
    pathResult := InputBox("Directory to search (e.g., /var/log, /):", "Find Large Files", "", "/")
    if !pathResult.Value
        return
    sizeResult := InputBox("Minimum file size (e.g., 100M, 1G):", "Find Large Files", "", "100M")
    if !sizeResult.Value
        return
}
; --- Process Management Helpers ---
FindProcessByName(*) {
    result := InputBox("Process name to search (pgrep):", "Find Process")
    if result.Value
        SendInput("pgrep -afil " . result.Value . "{Enter}")
}
KillProcessByPID(*) {
    result := InputBox("PID of the process to kill:", "Kill Process by PID")
    if result.Value {
        confirm := MsgBox("Are you sure you want to kill PID " . result.Value . "?", "Confirm Kill", "yn")
        if confirm = "Yes"
            SendInput("sudo kill -9 " . result.Value . "{Enter}")
    }
}
KillProcessesByName(*) {
    result := InputBox("Name of the process to kill:", "Kill Processes by Name")
    if result.Value {
        confirm := MsgBox("Are you sure you want to kill all processes matching '" . result.Value . "'?", "Confirm Kill", "yn")
        if confirm = "Yes"
            SendInput("sudo pkill -f " . result.Value . "{Enter}")
    }
}
GetProcessInfoByPID(*) {
    result := InputBox("PID of the process to inspect:", "Process Info")
    if result.Value
        SendInput("ps -p " . result.Value . " -o pid,ppid,user,%mem,%cpu,stat,start,time,cmd{Enter}")
}
; --- Network Helpers ---
PingHost(*) {
    result := InputBox("Host/IP to ping:", "Ping")
    if result.Value
        SendInput("ping -c 5 " . result.Value . "{Enter}")
}
DigDomain(*) {
    result := InputBox("Domain to query (Dig):", "DNS Query (Dig)")
    if result.Value
        SendInput("dig " . result.Value . " +short{Enter}")
}
TracerouteHost(*) {
    result := InputBox("Host/IP to trace route:", "Traceroute")
    if result.Value
        SendInput("traceroute " . result.Value . "{Enter}") ; or use mtr for enhanced view
}
; --- File and Directory Helpers ---
ListDirectoryContents(*) {
    result := InputBox("Directory path:", "List Directory", "", ".")
    if result.Value
        SendInput("ls -la " . result.Value . "{Enter}")
}
FindFileByName(*) {
    pathResult := InputBox("Directory to search in ('.' for current):", "Find File", "", ".")
    if !pathResult.Value
        return
    fileResult := InputBox("Filename to search (wildcards * supported):", "Find File")
    if !fileResult.Value
        return
    SendInput('find ' . pathResult.Value . ' -name "' . fileResult.Value . '"{Enter}')
}
CountFileLines(*) {
    result := InputBox("File path to count lines:", "Count Lines")
    if result.Value
        SendInput("wc -l " . result.Value . "{Enter}")
}
TailFile(*) {
    fileResult := InputBox("File path:", "View Last Lines")
    if !fileResult.Value
        return
    numLinesResult := InputBox("Number of lines (e.g., 20):", "View Last Lines", "", "20")
    if !numLinesResult.Value
    SendInput("tail -n " . numLinesResult.Value . " " . fileResult.Value . "{Enter}")
}
CompressDirectory(*) {
    dirToCompressResult := InputBox("Directory to compress:", "Compress Directory")
    if !dirToCompressResult.Value
        return
    archiveNameResult := InputBox("Name of the .tar.gz file:", "Compressed File Name", "", dirToCompressResult.Value ".tar.gz")
    if !archiveNameResult.Value
    SendInput("sudo tar -czvf " . archiveNameResult.Value . " " . dirToCompressResult.Value . "{Enter}")
}
DecompressArchive(*) {
    archiveToDecompressResult := InputBox("Path to .tar.gz file:", "Decompress Archive")
    if !archiveToDecompressResult.Value
        return
    destDirResult := InputBox("Destination directory ('.' for current):", "Destination Directory", "", ".")
    if !destDirResult.Value
    SendInput("sudo tar -xzvf " . archiveToDecompressResult.Value . " -C " . destDirResult.Value . "{Enter}")
}
; --- User and Permissions Helpers ---
GetUserGroups(*) {
    result := InputBox("Username:", "View Groups")
    if result.Value
        SendInput("id " . result.Value . "{Enter}")
}
CreateNewUser(*) {
    result := InputBox("New username:", "Create User")
    if result.Value
        SendInput("sudo adduser " . result.Value . "{Enter}")
}
AddUserToGroup(*) {
    userResult := InputBox("Username:", "Add User to Group")
    if !userResult.Value
        return
    groupResult := InputBox("Group name:", "Add User to Group")
    if !groupResult.Value
    SendInput("sudo usermod -aG " . groupResult.Value . " " . userResult.Value . "{Enter}")
}
ChangeFilePermissions(*) {
    permsResult := InputBox("Permissions (e.g., 755):", "Change Permissions")
    if !permsResult.Value
        return
    fileResult := InputBox("Path to file/directory:", "Change Permissions")
    if !fileResult.Value
    SendInput("sudo chmod " . permsResult.Value . " " . fileResult.Value . "{Enter}")
}
ChangeFileOwner(*) {
    ownerGroupResult := InputBox("New owner (user:group):", "Change Owner")
    if !ownerGroupResult.Value
        return
    fileResult := InputBox("Path to file/directory:", "Change Owner")
    if !fileResult.Value
    SendInput("sudo chown " . ownerGroupResult.Value . " " . fileResult.Value . "{Enter}")
}
; --- Systemd Helpers ---
ManageService(action) {
    ; This is a "factory function". Returns a new function (a closure) with the given 'action' (start, stop, etc.) built-in.
    Manage(p*) { ; Parameter p* is required to match menu signature, but not used.
        result := InputBox("Service name for '" . action . "':", "Systemd Service")
        if result.Value
            SendInput("sudo systemctl " . action . " " . result.Value . "{Enter}")
    }
    return Manage ; Return the inner function just defined.
}
GetServiceStatus(*) {
    result := InputBox("Service name to check status:", "Service Status")
    if result.Value
        SendInput("systemctl status " . result.Value . "{Enter}")
}
ViewServiceLogs(*) {
    result := InputBox("Service name to view logs:", "Service Logs")
    if result.Value
        SendInput("sudo journalctl -u " . result.Value . " -f{Enter}")
}