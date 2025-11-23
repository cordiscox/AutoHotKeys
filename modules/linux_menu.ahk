; Este es un pseudo-código o una representación lógica para AHK
; Las funciones como 'Menu()', 'Add()', 'Show()', 'InputBox()', 'SendInput()'
; se asumen que existen y funcionan como en tu ejemplo de Docker.

GetLinuxMenu() {
    LinuxMenu := Menu()
    resourceMenu := Menu()
    processMenu := Menu()
    networkMenu := Menu()
    fileMenu := Menu()
    userPermMenu := Menu()
    systemdMenu := Menu()

      ; --- Resources Submenu ---
    resourceMenu.Add("Basic System Summary", (*) => SendInput("uptime{Enter}{Sleep 500}uname -a{Enter}{Sleep 500}lsb_release -a || cat /etc/os-release{Enter}"))
    resourceMenu.Add("Top 10 by CPU (top-style)", (*) => SendInput("ps -eo pid,user,pri,ni,vsz,rss,%cpu,%mem,time,comm --sort=-%cpu | head -n 11 | column -t{Enter}"))
    resourceMenu.Add("Top 10 by MEM (top-style)", (*) => SendInput("ps -eo pid,user,pri,ni,vsz,rss,%cpu,%mem,time,comm --sort=-%mem | head -n 11 | column -t{Enter}"))
     resourceMenu.Add("Top 10 Processes by CPU", (*) => SendInput("ps aux --sort=-%cpu | head -n 11{Enter}"))
    resourceMenu.Add("Top 10 Processes by Memory", (*) => SendInput("ps aux --sort=-%mem | head -n 11{Enter}"))
    resourceMenu.Add("Detailed Memory Usage", (*) => SendInput("free -h{Enter}"))
    resourceMenu.Add("Check Disk and Large Files (>90%)", CheckDiskAndLargeFiles) ; Calls a helper
    resourceMenu.Add("List Large Files (>100MB)", ListLargeFiles) ; Calls a helper
    resourceMenu.Add("Disk Usage in Current Directory", (*) => SendInput("du -sh . 2>/dev/null{Enter}"))
    LinuxMenu.Add("System Info and Resources", resourceMenu)
    
    ; --- Process Management Submenu ---
    processMenu.Add("List All Processes", (*) => SendInput("ps aux | less{Enter}"))
    processMenu.Add("Process Tree (pstree)", (*) => SendInput("pstree -p{Enter}"))
    processMenu.Add("Search Process by Name", FindProcessByName) ; Calls a helper
    processMenu.Add("Kill Process by PID", KillProcessByPID) ; Calls a helper
    processMenu.Add("Kill Processes by Name", KillProcessesByName) ; Calls a helper
    processMenu.Add("View Detailed Process Info by PID", GetProcessInfoByPID) ; Calls a helper
    LinuxMenu.Add("Process Management", processMenu)

  ; --- Network Submenu ---
    networkMenu.Add("Show Network Interfaces and IPs", (*) => SendInput("ip a{Enter}"))
    networkMenu.Add("Show Routing Table", (*) => SendInput("ip r{Enter}"))
    networkMenu.Add("List Open Ports (Listening)", (*) => SendInput("sudo ss -tulnp{Enter}"))
    networkMenu.Add("Connectivity Test (Ping)", PingHost) ; Calls a helper
    networkMenu.Add("DNS Resolution (Dig)", DigDomain) ; Calls a helper
    networkMenu.Add("Trace Route to Host (Traceroute)", TracerouteHost) ; Calls a helper
    LinuxMenu.Add("Network and Connectivity", networkMenu)

    ; --- Files and Directories Submenu ---
    fileMenu.Add("List Directory Contents", ListDirectoryContents) ; Calls a helper
    fileMenu.Add("Find File by Name", FindFileByName) ; Calls a helper
    fileMenu.Add("Count Lines in File", CountFileLines) ; Calls a helper
    fileMenu.Add("View Last N Lines of File", TailFile) ; Calls a helper
    fileMenu.Add("Compress Directory (tar.gz)", CompressDirectory) ; Calls a helper
    fileMenu.Add("Decompress Archive (tar.gz)", DecompressArchive) ; Calls a helper
    LinuxMenu.Add("File and Directory Management", fileMenu)

    ; --- Users and Permissions Submenu ---
    userPermMenu.Add("List System Users", (*) => SendInput("cat /etc/passwd | cut -d: -f1,3,4,5{Enter}"))
    userPermMenu.Add("List System Groups", (*) => SendInput("cat /etc/group | cut -d: -f1,3{Enter}"))
    userPermMenu.Add("View User's Groups", GetUserGroups) ; Calls a helper
    userPermMenu.Add("Create New User", CreateNewUser) ; Calls a helper
    userPermMenu.Add("Add User to Group", AddUserToGroup) ; Calls a helper
    userPermMenu.Add("Change File Permissions (chmod)", ChangeFilePermissions) ; Calls a helper
    userPermMenu.Add("Change File Owner/Group (chown)", ChangeFileOwner) ; Calls a helper
    LinuxMenu.Add("User and Permission Management", userPermMenu)

    ; --- Systemd Submenu ---
    systemdMenu.Add("Service Status", GetServiceStatus) ; Calls a helper
    systemdMenu.Add("Start Service", ManageService("start")) ; Reuses management helper
    systemdMenu.Add("Stop Service", ManageService("stop")) ; Reuses management helper
    systemdMenu.Add("Restart Service", ManageService("restart")) ; Reuses management helper
    systemdMenu.Add("Enable Service at Boot", ManageService("enable")) ; Reuses management helper
    systemdMenu.Add("Disable Service at Boot", ManageService("disable")) ; Reuses management helper
    systemdMenu.Add("View Service Logs (journalctl)", ViewServiceLogs) ; Calls a helper
    systemdMenu.Add("View All Active Services", (*) => SendInput("systemctl list-units --type=service --state=running | less{Enter}"))
    LinuxMenu.Add("Service Management (Systemd)", systemdMenu)

    Return LinuxMenu
}
