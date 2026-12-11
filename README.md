# k8s-cluster-setup

One-click scripts to bootstrap a Kubernetes 1.31 cluster (1 Master + 1 Worker) on Ubuntu 22.04 with kubeadm + containerd + Flannel CNI.

## Environment

| Item | Spec |
|------|------|
| OS | Ubuntu 22.04 |
| Kubernetes | v1.31.0 |
| Container Runtime | containerd |
| CNI | Flannel |
| Master IP | 192.168.137.130 |

### VM Requirements

| Node | CPU | RAM | IP |
|------|-----|-----|----|
| Master | 2+ | 2GB+ | 192.168.137.130 |
| Worker | 2+ | 2GB+ | 192.168.137.x |

## Usage

### Step 1 — Clone repo on both VMs

git clone https://github.com/<your-username>/k8s-cluster-setup.git
cd k8s-cluster-setup
chmod +x common.sh master.sh worker.sh

### Step 2 — Run common setup on both VMs

./common.sh

### Step 3 — Run master setup on Master Node only

./master.sh

### Step 4 — Copy join command to Worker Node

scp ubuntu@192.168.137.130:/tmp/join_command.sh /tmp/

### Step 5 — Run worker setup on Worker Node

./worker.sh

### Step 6 — Verify on Master Node

kubectl get nodes -w

Expected output:

NAME       STATUS   ROLES           AGE   VERSION
master     Ready    control-plane   ...   v1.31.0
worker     Ready    <none>          ...   v1.31.0

## Notes

- If using single node cluster, master.sh already removes the control-plane taint
- Join token expires after 24h; regenerate with:

kubeadm token create --print-join-command

- Always snapshot your VM after each major step
