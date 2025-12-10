#! /bin/bash
# Programming and idea by : Iman Homayouni
# GitLab : http://gitlab.homayouni.info/
# Email : iman@homayouni.info
# Last update : Wed, 10 Dec 2025 14:24:28
# chrony-air-gap [main branch]
# -------------------------------------------------------------------------------------------------------- #


# change dir to temp
cd /tmp/

# download check-root-privilege project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/check-root-privilege -b main

# run check-root-privilege script
bash check-root-privilege/check-root-privilege.sh &> /dev/null
[ "$?" != "0" ] && echo 'Permission denied. use root user' && exit 1

# download find-os-version project
git -c http.sslVerify=false clone https://gitlab.homayouni.info/homayouni/find-os-version -b main

# run find-os-version script
bash find-os-version/find-os-version.sh | grep -i 'noble' &> /dev/null
[ "$?" != "0" ] && echo 'Only noble distribution [Linux Ubuntu 24.04] supported' && exit 1

# update packages
apt-get update

# install some packages on system
apt-get install -y chrony net-tools xinetd rdate

# create backup from chrony.conf
cp /etc/chrony/chrony.conf /etc/chrony/.chrony.conf.backup

# configure chrony.conf file
cat << EOF > /etc/chrony/chrony.conf
confdir /etc/chrony/conf.d
sourcedir /run/chrony-dhcp
sourcedir /etc/chrony/sources.d
keyfile /etc/chrony/chrony.keys
driftfile /var/lib/chrony/chrony.drift
ntsdumpdir /var/lib/chrony
logdir /var/log/chrony
maxupdateskew 100.0
rtcsync
makestep 1 3
leapsectz right/UTC
local stratum 10
allow all
port 123
EOF

# enable chrony service to start at boot
systemctl enable chrony xinetd

# stop chrony and xinetd service
systemctl stop chrony xinetd

# create backup from /etc/xinetd.d/time file
cp /etc/xinetd.d/time /etc/xinetd.d/.time.orig

# configure time file
cat << EOF > /etc/xinetd.d/time
service time
{
    disable         = no
    type            = INTERNAL
    id              = time-stream
    socket_type     = stream
    protocol        = tcp
    user            = root
    wait            = no
}

service time
{
    disable         = yes
    type            = INTERNAL
    id              = time-dgram
    socket_type     = dgram
    protocol        = udp
    user            = root
    wait            = yes
}
EOF

# print msg on terminal
echo -e "[>] ---------------------------------------------------------------------------------------------------------------------- [<]"
echo -e "[>] Fetches the server's response date from Google's headers and converts it to epoch time (If you have internet access)."
echo -e "[>]   curl -sI https://google.com | grep -i '^date:' | cut -d' ' -f2- | xargs -I{} date -d "{}" +%s"
echo -e "[>]"
echo -e "[>] Sets the system date and time manually using the given Unix epoch timestamp : "
echo -e "[>]   date -s @epoch-time"
echo -e "[>]"
echo -e "[>] To start chrony and xinetd service : "
echo -e "[>]   systemctl start chrony xinetd"
echo -e "[>]"
echo -e "[>] To Shows the current synchronization status and performance statistics of the local NTP system : "
echo -e "[>]   chronyc tracking"
echo -e "[>]"
echo -e "[>] Lists all NTP time sources and their synchronization state : "
echo -e "[>]   chronyc sources"
echo -e "[>]"
echo -e "[>] Displays all listening network ports with their associated protocols, process IDs, and program names : "
echo -e "[>]   netstat -puntl"
echo -e "[>] ---------------------------------------------------------------------------------------------------------------------- [<]"
