#!/usr/bin/env bash
set -euo pipefail
base_dir="$(cd "$(dirname "$BASH_SOURCE")"; pwd -P; cd - >/dev/null;)"
source "${base_dir}"/bach.sh

@setup-test {
    @ignore common_logger
}

function load-common_checkSystem() {
    @load_function "${base_dir}/common.sh" common_checkSystem
}

test-ASSERT-FAIL-01-common_checkSystem-empty() {
    load-common_checkSystem
    @mock command -v yum === @false
    @mock command -v apt-get === @false
    common_checkSystem
}

test-02-common_checkSystem-yum() {
    load-common_checkSystem
    @mock command -v yum === @echo /usr/bin/yum
    @mock command -v apt-get === @false
    common_checkSystem
    echo "$sys_type"
    echo "$sep"
}

test-02-common_checkSystem-yum-assert() {
    sys_type="yum"
    sep="-"
    echo "$sys_type"
    echo "$sep"
}


test-03-common_checkSystem-apt() {
    load-common_checkSystem
    @mock command -v yum === @false
    @mock command -v apt-get === @echo /usr/bin/apt-get
    common_checkSystem
    echo "$sys_type"
    echo "$sep"
}

test-03-common_checkSystem-apt-assert() {
    sys_type="apt-get"
    sep="="
    echo "$sys_type"
    echo "$sep"
}

function load-common_checkInstalled() {
    @load_function "${base_dir}/common.sh" common_checkInstalled
}

test-04-common_checkInstalled-all-installed-yum() {
    load-common_checkInstalled
    sys_type="yum"

    @mocktrue yum list installed

    @mock grep som-manager === @echo som-manager.x86_64 5.0.0-1 @som
    @mkdir /var/ossec

    @mock grep som-indexer === @echo som-indexer.x86_64 1.13.2-1 @som
    @mkdir /var/lib/som-indexer/
    @mkdir /usr/share/som-indexer
    @mkdir /etc/som-indexer

    @mock grep filebeat === @echo filebeat.x86_64 7.10.2-1 @som
    @mkdir /var/lib/filebeat/
    @mkdir /usr/share/filebeat
    @mkdir /etc/filebeat

    @mock grep som-dashboard === @echo som-dashboard.x86_64
    @mkdir /var/lib/som-dashboard/
    @mkdir /usr/share/som-dashboard/
    @mkdir /etc/som-dashboard

    common_checkInstalled
    @echo $som_installed
    @echo $som_remaining_files
    @rmdir /var/ossec

    @echo $indexer_installed
    @echo $indexer_remaining_files
    @rmdir /var/lib/som-indexer/
    @rmdir /usr/share/som-indexer
    @rmdir /etc/som-indexer

    @echo $filebeat_installed
    @echo $filebeat_remaining_files
    @rmdir /var/lib/filebeat/
    @rmdir /usr/share/filebeat
    @rmdir /etc/filebeat

    @echo $dashboard_installed
    @echo $dashboard_remaining_files
    @rmdir /var/lib/som-dashboard/
    @rmdir /usr/share/som-dashboard/
    @rmdir /etc/som-dashboard/

}

test-05-common_checkInstalled-all-installed-yum-assert() {
    @echo "som-manager.x86_64 5.0.0-1 @som"
    @echo 1

    @echo "som-indexer.x86_64 4.6.0-1 @som"
    @echo 1

    @echo "filebeat.x86_64 7.10.2-1 @som"
    @echo 1

    @echo "som-dashboard.x86_64"
    @echo 1
}


test-05-common_checkInstalled-all-installed-apt() {
    load-common_checkInstalled
    sys_type="apt-get"

    @mocktrue apt list --installed

    @mock grep som-manager === @echo som-manager/now 4.2.5-1 amd64 [installed,local]
    @mkdir /var/ossec

    @mock grep som-indexer === @echo som-indexer/stable,now 1.13.2-1 amd64 [installed]

    @mkdir /var/lib/som-indexer/
    @mkdir /usr/share/som-indexer
    @mkdir /etc/som-indexer

    @mock grep filebeat === @echo filebeat/now 7.10.2 amd64 [installed,local]
    @mkdir /var/lib/filebeat/
    @mkdir /usr/share/filebeat
    @mkdir /etc/filebeat

    @mock grep som-dashboard === @echo som-dashboard/now 1.13.2 amd64 [installed,local]
    @mkdir /var/lib/som-dashboard/
    @mkdir /usr/share/som-dashboard/
    @mkdir /etc/som-dashboard

    common_checkInstalled
    @echo $som_installed
    @echo $som_remaining_files
    @rmdir /var/ossec

    @echo $indexer_installed
    @echo $indexer_remaining_files
    @rmdir /var/lib/som-indexer/
    @rmdir /usr/share/som-indexer
    @rmdir /etc/som-indexer

    @echo $filebeat_installed
    @echo $filebeat_remaining_files
    @rmdir /var/lib/filebeat/
    @rmdir /usr/share/filebeat
    @rmdir /etc/filebeat

    @echo $dashboard_installed
    @echo $dashboard_remaining_files
    @rmdir /var/lib/som-dashboard/
    @rmdir /usr/share/som-dashboard/
    @rmdir /etc/som-dashboard/

}

test-05-common_checkInstalled-all-installed-apt-assert() {
    @echo "som-manager/now 4.2.5-1 amd64 [installed,local]"
    @echo 1

    @echo "som-indexer/stable,now 1.13.2-1 amd64 [installed]"
    @echo 1

    @echo "filebeat/now 7.10.2 amd64 [installed,local]"
    @echo 1

    @echo "som-dashboard/now 1.13.2 amd64 [installed,local]"
    @echo 1
}

test-06-common_checkInstalled-nothing-installed-apt() {
    load-common_checkInstalled
    sys_type="apt-get"

    @mocktrue apt list --installed

    @mock grep som-manager

    @mock grep som-indexer


    @mock grep filebeat

    @mock grep som-dashboard

    common_checkInstalled
    @echo $som_installed
    @echo $som_remaining_files

    @echo $indexer_installed
    @echo $indexer_remaining_files

    @echo $filebeat_installed
    @echo $filebeat_remaining_files

    @echo $dashboard_installed
    @echo $dashboard_remaining_files
}

test-06-common_checkInstalled-nothing-installed-apt-assert() {
    @echo ""
    @echo ""

    @echo ""
    @echo ""

    @echo ""
    @echo ""

    @echo ""
    @echo ""
}

test-07-common_checkInstalled-nothing-installed-yum() {
    load-common_checkInstalled
    sys_type="yum"

    @mocktrue yum list installed

    @mock grep som-manager

    @mock grep som-indexer


    @mock grep filebeat

    @mock grep som-dashboard

    common_checkInstalled
    @echo $som_installed
    @echo $som_remaining_files

    @echo $indexer_installed
    @echo $indexer_remaining_files

    @echo $filebeat_installed
    @echo $filebeat_remaining_files

    @echo $dashboard_installed
    @echo $dashboard_remaining_files
}

test-07-common_checkInstalled-nothing-installed-yum-assert() {
    @echo ""
    @echo ""

    @echo ""
    @echo ""

    @echo ""
    @echo ""

    @echo ""
    @echo ""
}
