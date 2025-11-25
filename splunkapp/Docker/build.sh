#!/bin/bash

som_branch=$1
checksum=$2
revision=$3

som_version=""
splunk_version=""

build_dir="/pkg"
destination_dir="/som_splunk_app"
checksum_dir="/var/local/checksum"
package_json="${build_dir}/package.json"

download_sources() {
    if ! curl -L https://github.com/som/som-splunk/tarball/${som_branch} | tar zx ; then
        echo "Error downloading the source code from GitHub."
        exit 1
    fi
    mv som-* ${build_dir}
    som_version=$(python -c "import json, os; f=open(\""${package_json}"\"); pkg=json.load(f); f.close(); print(pkg[\"version\"])")
    splunk_version=$(python -c "import json, os; f=open(\""${package_json}"\"); pkg=json.load(f); f.close(); print(pkg[\"splunk\"])")}
}

remove_execute_permissions() {
    chmod -R -x+X * ./SplunkAppForSom/appserver
}

build_package() {

    download_sources

    cd ${build_dir}

    remove_execute_permissions

    if [ -z ${revision} ]; then
        som_splunk_pkg_name="som_splunk-${som_version}_${splunk_version}.tar.gz"
    else
        som_splunk_pkg_name="som_splunk-${som_version}_${splunk_version}-${revision}.tar.gz"
    fi

    tar -zcf ${som_splunk_pkg_name} SplunkAppForSom

    mv ${som_splunk_pkg_name} ${destination_dir}

    if [ ${checksum} = "yes" ]; then
        cd ${destination_dir} && sha512sum "${som_splunk_pkg_name}" > "${checksum_dir}/${som_splunk_pkg_name}".sha512
    fi

    exit 0
}

build_package