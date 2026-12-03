#!/bin/sh
# Setup hostname
echo $1 > /etc/hostname
echo '127.0.0.1 $1' >> /etc/hosts

# Generate locales (only en_US.UTF-8 for now)
sed -i -e '/en_US\.UTF-8/s/^# //g' /etc/locale.gen
locale-gen
update-locale LANG=en_US.UTF8

# Change plymouth default theme
plymouth-set-default-theme mobian

# Load phosh on startup if package is installed
if [ -f /usr/bin/phosh-session ] || [ -f /usr/bin/phosh ]; then
    PHOSH_SERVICE=""
    if [ -f /usr/lib/systemd/system/phosh.service ]; then
        PHOSH_SERVICE=/usr/lib/systemd/system/phosh.service
    elif [ -f /lib/systemd/system/phosh.service ]; then
        PHOSH_SERVICE=/lib/systemd/system/phosh.service
    fi
    if [ -n "$PHOSH_SERVICE" ]; then
        mkdir -p /etc/systemd/system/graphical.target.wants
        ln -sf "$PHOSH_SERVICE" /etc/systemd/system/graphical.target.wants/phosh.service 2>/dev/null || true
        mkdir -p /var/lib/systemd/deb-systemd-helper-enabled/graphical.target.wants
        ln -sf "$PHOSH_SERVICE" /var/lib/systemd/deb-systemd-helper-enabled/graphical.target.wants/phosh.service 2>/dev/null || true
    fi
    systemctl enable phosh.service 2>/dev/null || true
    systemctl enable phoc.service 2>/dev/null || true
fi

