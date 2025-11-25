#!/bin/bash
set -e

som_branch=$1

download_sources() {
    if ! curl -L https://github.com/som/som-puppet/tarball/${som_branch} | tar zx ; then
        echo "Error downloading the source code from GitHub."
        exit 1
    fi
    cd som-*
}

build_module() {

    download_sources

    pdk build --force --target-dir=/tmp/output/

    exit 0
}

build_module
