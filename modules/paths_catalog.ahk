#Requires AutoHotkey v2.0
; ============ paths_catalog.ahk ============

GetPathsCatalog() {
    user := "cordiscox"  ; ajustá si cambia el usuario
    home := "/home/" user

    return Map(
        "Sistema Base", Map(
            "Root",              "/",
            "Home",              home,
            "User Bin",          home "/bin",
            "Temp",              "/tmp",
            "Logs (global)",     "/var/log",
            "Config (/etc)",     "/etc",
            "Crontab",           "/etc/cron.d",
            "Environment Vars",  "/etc/environment",
            "Profile.d Scripts", "/etc/profile.d",
            "Fstab",             "/etc/fstab",
            "Hosts File",        "/etc/hosts",
            "DNS Resolve",       "/etc/resolv.conf",
            "Motd Banner",       "/etc/motd"
        ),

        "SSH & Usuarios", Map(
            "SSH Config",          "/etc/ssh/sshd_config",
            "SSH Keys",            home "/.ssh",
            "Known Hosts",         home "/.ssh/known_hosts",
            "Users (/etc/passwd)", "/etc/passwd",
            "Groups (/etc/group)", "/etc/group",
            "Shadow Passwords",    "/etc/shadow",
            "Sudoers",             "/etc/sudoers"
        ),

        "Logs del Sistema", Map(
            "Syslog",             "/var/log/syslog",
            "Auth Log",           "/var/log/auth.log",
            "Kernel Log",         "/var/log/kern.log",
            "Dmesg Log",          "/var/log/dmesg",
            "Boot Log",           "/var/log/boot.log",
            "Journal (systemd)",  "/var/log/journal"
        ),

        "Servicios Web", Map(
            "Nginx", Map(
                "Conf",          "/etc/nginx/nginx.conf",
                "Sites",         "/etc/nginx/sites-available",
                "Logs",          "/var/log/nginx"
            ),
            "Apache", Map(
                "Conf",          "/etc/apache2/apache2.conf",
                "Sites",         "/etc/apache2/sites-available",
                "Logs",          "/var/log/apache2"
            )
        ),

        "Bases de Datos", Map(
            "PostgreSQL", Map(
                "Conf",          "/etc/postgresql",
                "Data",          "/var/lib/postgresql",
                "Logs",          "/var/log/postgresql"
            ),
            "MySQL/MariaDB", Map(
                "Conf",          "/etc/mysql",
                "Data",          "/var/lib/mysql",
                "Logs",          "/var/log/mysql"
            )
        ),

        "Contenedores", Map(
            "Docker", Map(
                "Root",          "/var/lib/docker",
                "daemon.json",   "/etc/docker/daemon.json",
                "Service",       "/lib/systemd/system/docker.service",
                "Containers Logs", "/var/lib/docker/containers"
            ),
            "containerd", Map(
                "config.toml",   "/etc/containerd/config.toml"
            )
        ),

        "Kubernetes", Map(
            "Kubeconfig",        home "/.kube/config",
            "Manifests",         "/etc/kubernetes/manifests",
            "Kubelet Units",     "/etc/systemd/system/kubelet.service.d",
            "Minikube Dir",      home "/.minikube"
        ),

        "DevOps / CI-CD", Map(
            "Git Config",        home "/.gitconfig",
            "Jenkins Home",      "/var/lib/jenkins",
            "Jenkins Config",    "/etc/default/jenkins",
            "Ansible Inventory", "/etc/ansible/hosts",
            "Terraform Config",  home "/.terraform.d",
            "ArgoCD Manifests",  "/etc/argocd",
            "Prometheus.yml",    "/etc/prometheus/prometheus.yml",
            "Grafana.ini",       "/etc/grafana/grafana.ini",
            "Grafana Data",      "/var/lib/grafana"
        ),

        "Dev / Apps", Map(
            "n8n Project",       home "/n8n",
            "Python Venvs",      home "/.venv",
            "Pip Config",        "/etc/pip.conf",
            "Node Global Modules","/usr/lib/node_modules",
            "VSCode Settings",   home "/.config/Code/User/settings.json",
            "Bash RC",           home "/.bashrc",
            "ZSH RC",            home "/.zshrc"
        ),

        "Red & Firewall", Map(
            "Network Interfaces", "/etc/network/interfaces",
            "Netplan",            "/etc/netplan",
            "UFW",                "/etc/ufw/ufw.conf",
            "iptables v4",        "/etc/iptables/rules.v4",
            "hosts.allow",        "/etc/hosts.allow",
            "hosts.deny",         "/etc/hosts.deny"
        ),

        "Empresarial / Seguridad", Map(
            "LDAP",               "/etc/ldap/ldap.conf",
            "SSSD",               "/etc/sssd/sssd.conf",
            "Auditd",             "/etc/audit/auditd.conf",
            "Fail2Ban",           "/etc/fail2ban/jail.conf",
            "SELinux",            "/etc/selinux/config"
        ),

        "Cloud / CLI", Map(
            "AWS config",        home "/.aws/config",
            "AWS credentials",   home "/.aws/credentials",
            "GCloud SDK",        home "/.config/gcloud",
            "docker-compose",    "/usr/local/bin/docker-compose"
        )
    )
}
