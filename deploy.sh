#!/bin/bash
set -e
T="sudo -n runuser -u tomcat -- env CATALINA_HOME=/usr/share/tomcat10 CATALINA_BASE=/var/lib/tomcat10"
cd /workspaces/codespaces-blank/OnlineStore
mvn clean package -DskipTests
$T /usr/share/tomcat10/bin/shutdown.sh || true
sleep 4
sudo rm -rf /var/lib/tomcat10/webapps/OnlineStore \
            /var/lib/tomcat10/webapps/OnlineStore.war \
            /var/lib/tomcat10/work/Catalina/localhost/OnlineStore
sudo -n service mysql start || true
sudo cp target/OnlineStore.war /var/lib/tomcat10/webapps/
$T /usr/share/tomcat10/bin/startup.sh
echo "Done. Wait about 15 seconds, then Ctrl+F5"
