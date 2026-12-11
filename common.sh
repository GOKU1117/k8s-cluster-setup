#!/usr/bin/env bash

set -euo pipefail

MASTER_IP="192.168.137.130"
K8S_VERSION="1.31.0-1.1"

setup_system() {
    sudo swapoff -a
    sudo sed -i '/swap/s/^/#/' /etc/fstab

    sudo modprobe overlay
    sudo modprobe br_netfilter
    echo -e 'overlay\nbr_netfilter' | sudo tee /etc/modules-load.d/containerd.conf

    sudo tee /etc/sysctl.d/kubernetes.conf <<EOF
net.bridge.bridge-nf-call-ip6tables = 1
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
EOF
    sudo sysctl --system
}

install_containerd() {
    sudo apt-get update -y
    sudo apt-get install -y ca-certificates curl
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
        -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc

    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
https://download.docker.com/linux/ubuntu \
$(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
        sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    sudo apt-get update -y
    sudo apt-get install -y containerd.io
    sudo systemctl enable containerd

    sudo mkdir -p /etc/containerd
    containerd config default | sudo tee /etc/containerd/config.toml
    sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
    sudo systemctl restart containerd
}

install_k8s_tools() {
    sudo apt-get update -y
    sudo apt-get install -y apt-transport-https ca-certificates curl gpg

    ls -d /etc/apt/keyrings 2>/dev/null || sudo mkdir -p -m 755 /etc/apt/keyrings

    curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.31/deb/Release.key | \
        sudo gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

    echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] \
https://pkgs.k8s.io/core:/stable:/v1.31/deb/ /' | \
        sudo tee /etc/apt/sources.list.d/kubernetes.list

    sudo apt-get update -y
    sudo apt-get install -y \
        kubelet="${K8S_VERSION}" \
        kubeadm="${K8S_VERSION}" \
        kubectl="${K8S_VERSION}"
    sudo apt-mark hold kubelet kubeadm kubectl
}

setup_system
install_containerd
install_k8s_tools

echo "=== common setup done ==="