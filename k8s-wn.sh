#!/bin/bash
set -eux

####################################################
# System Update
####################################################

sudo apt update && sudo apt upgrade -y

####################################################
# Disable Swap
####################################################

sudo swapoff -a
sudo sed -i '/ swap / s/^/#/' /etc/fstab

####################################################
# Kernel Modules
####################################################

cat <<EOF | sudo tee /etc/modules-load.d/kubernetes.conf
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter

####################################################
# Sysctl Settings
####################################################

cat <<EOF | sudo tee /etc/sysctl.d/kubernetes.conf
net.bridge.bridge-nf-call-ip6tables = 1
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
EOF

sudo sysctl --system

####################################################
# Dependencies
####################################################

sudo apt install -y \
  curl \
  gnupg2 \
  software-properties-common \
  apt-transport-https \
  ca-certificates \
  unzip

####################################################
# Install AWS CLI
####################################################

curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
  -o "awscliv2.zip"

unzip awscliv2.zip

sudo ./aws/install

aws --version

####################################################
# Install Docker
####################################################

sudo apt remove -y \
  docker.io \
  docker-compose \
  docker-compose-v2 \
  docker-doc \
  podman-docker \
  containerd \
  runc || true

sudo install -m 0755 -d /etc/apt/keyrings

sudo curl -fsSL \
  https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc

sudo chmod a+r /etc/apt/keyrings/docker.asc

cat <<EOF | sudo tee /etc/apt/sources.list.d/docker.sources
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update

sudo apt install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

sudo systemctl enable docker
sudo systemctl start docker

####################################################
# Configure Containerd
####################################################

sudo mkdir -p /etc/containerd

containerd config default | sudo tee /etc/containerd/config.toml >/dev/null

sudo sed -i \
  's/SystemdCgroup = false/SystemdCgroup = true/' \
  /etc/containerd/config.toml

sudo systemctl restart containerd
sudo systemctl enable containerd

####################################################
# Kubernetes Repository
####################################################

sudo mkdir -p /etc/apt/keyrings

curl -fsSL \
  https://pkgs.k8s.io/core:/stable:/v1.30/deb/Release.key | \
  sudo gpg --dearmor \
  -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.30/deb/ /" | \
  sudo tee /etc/apt/sources.list.d/kubernetes.list

sudo apt update

sudo apt install -y \
  kubelet \
  kubeadm \
  kubectl

sudo apt-mark hold \
  kubelet \
  kubeadm

####################################################
# Wait For Join Command In S3
####################################################

until aws s3 cp \
  s3://k8s-join-command-s3-storage/join-command.sh \
  /tmp/join-command.sh
do
  echo "Waiting for join command..."
  sleep 15
done

chmod +x /tmp/join-command.sh

####################################################
# Join Kubernetes Cluster
####################################################

sudo bash /tmp/join-command.sh

####################################################
# Cleanup AWS CLI Installation Files
####################################################

rm -rf aws
rm -f awscliv2.zip

echo "Worker node joined cluster successfully"