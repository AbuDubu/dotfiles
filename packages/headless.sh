#!/usr/bin/env bash
# Make a Fedora laptop usable as a headless box. Needs sudo. Safe to re-run.
#
#   sudo ./packages/headless.sh
#
#   1. Lid shut on AC (or docked): keep running. Lid shut on battery: suspend
#      as normal, so it doesn't drain sitting in a bag.
#   2. Don't auto-suspend on AC at the GDM login screen (after a reboot,
#      before anyone logs in). Your own session's setting is per-user:
#        gsettings set org.gnome.settings-daemon.plugins.power \
#            sleep-inactive-ac-type nothing
#   3. Tailscale: enable the daemon and log in (prints a URL to open).
#   4. SSH: keys only, no root login. SKIPPED until your user has an
#      ~/.ssh/authorized_keys, so this can't lock you out. Existing SSH
#      sessions stay up when sshd reloads.
set -euo pipefail

[ "$EUID" -eq 0 ] || { echo "run with sudo" >&2; exit 1; }
USER_NAME="${SUDO_USER:?run this via sudo from your own user}"
USER_HOME="$(getent passwd "$USER_NAME" | cut -d: -f6)"
step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

step "lid switch: ignore on AC/docked, suspend on battery"
install -d /etc/systemd/logind.conf.d
cat > /etc/systemd/logind.conf.d/10-headless.conf <<'EOF'
# Lid closed on AC or docked: keep running (headless). On battery: suspend.
[Login]
HandleLidSwitch=suspend
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF
# logind re-reads its config on SIGHUP; restarting it could end GUI sessions.
systemctl kill -s HUP systemd-logind

if [ -d /etc/dconf ] && id gdm > /dev/null 2>&1; then
    step "GDM login screen: no idle suspend on AC"
    install -d /etc/dconf/db/gdm.d
    cat > /etc/dconf/db/gdm.d/10-no-ac-suspend <<'EOF'
[org/gnome/settings-daemon/plugins/power]
sleep-inactive-ac-type='nothing'
EOF
    if [ ! -e /etc/dconf/profile/gdm ]; then
        install -d /etc/dconf/profile
        cat > /etc/dconf/profile/gdm <<'EOF'
user-db:user
system-db:gdm
file-db:/usr/share/gdm/greeter-dconf-defaults
EOF
    fi
    dconf update
fi

step "tailscale"
systemctl enable --now tailscaled
if tailscale status > /dev/null 2>&1; then
    echo "already logged in: $(tailscale ip -4 2>/dev/null | head -1)"
else
    # --operator lets your user run `tailscale` without sudo afterwards.
    tailscale up --operator="$USER_NAME"
fi

step "ssh: keys only"
if [ -s "$USER_HOME/.ssh/authorized_keys" ]; then
    conf=/etc/ssh/sshd_config.d/10-keys-only.conf
    # sshd uses the FIRST value it reads for each option, and the
    # sshd_config.d files are read in name order, so 10- beats Fedora's 50-.
    cat > "$conf" <<'EOF'
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
EOF
    if sshd -t; then
        systemctl reload sshd
        sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication|permitrootlogin) '
    else
        rm -f "$conf"
        echo "sshd rejected the config; removed it, nothing changed" >&2
    fi
else
    echo "SKIPPED: $USER_HOME/.ssh/authorized_keys is missing or empty."
    echo "Add your key from the machine you SSH in from first:"
    echo "    ssh-copy-id $USER_NAME@$(hostname)"
    echo "check that 'ssh -o PasswordAuthentication=no $USER_NAME@$(hostname)' works, then re-run this."
fi

echo
echo "done."
