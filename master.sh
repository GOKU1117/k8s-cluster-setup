#!/usr/bin/env bash

set -euo pipefail

MASTER_IP="192.168.137.130"
POD_CIDR="10.244.0.0/16"

init_cluster() {
    sudo kubeadm init \
        --apiserver-advertise-address="${MASTER_IP}" \
        --control-plane-endpoint="${MASTER_IP}" \
        --pod-network-cidr="${POD_CIDR}"
}

setup_kubeconfig() {
    mkdir -p "$HOME/.kube"
    sudo cp -i /etc/kubernetes/admin.conf "$HOME/.kube/config"
    sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
}

install_cni() {
    kubectl apply -f https://raw.githubusercontent.com/flannel-io/flannel/master/Documentation/kube-flannel.yml
}

setup_single_node() {
    kubectl taint nodes --all node-role.kubernetes.io/control-plane-
}

setup_kubectl_alias() {
    grep -qxF 'alias k=kubectl' ~/.bashrc || echo 'alias k=kubectl' >> ~/.bashrc
    grep -qxF 'source <(kubectl completion bash)' ~/.bashrc || \
        echo 'source <(kubectl completion bash)' >> ~/.bashrc
    grep -qxF 'complete -o default -F __start_kubectl k' ~/.bashrc || \
        echo 'complete -o default -F __start_kubectl k' >> ~/.bashrc
    sudo apt-get install -y bash-completion
    source ~/.bashrc
}

save_join_command() {
    kubeadm token create --print-join-command > /tmp/join_command.sh
    chmod +x /tmp/join_command.sh
    echo "=== join command saved to /tmp/join_command.sh ==="
    cat /tmp/join_command.sh
}

init_cluster
setup_kubeconfig
install_cni
setup_kubectl_alias
save_join_command

echo ""
echo "=== master setup done ==="
echo "=== copy /tmp/join_command.sh to worker node and run it ==="