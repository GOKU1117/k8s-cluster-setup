#!/usr/bin/env bash

set -euo pipefail

MASTER_IP="192.168.137.130"

check_join_command() {
    if [[ ! -f /tmp/join_command.sh ]]; then
        echo "ERROR: /tmp/join_command.sh not found"
        echo "copy it from master: scp ubuntu@${MASTER_IP}:/tmp/join_command.sh /tmp/"
        exit 1
    fi
}

join_cluster() {
    sudo bash /tmp/join_command.sh
}

check_join_command
join_cluster

echo "=== worker setup done ==="