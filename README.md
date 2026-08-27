Here is a cleaned-up, simple README matching your **current 2-node Azure setup**.

````markdown
# Azure Self-Managed Kubernetes with Terraform

Deploy a self-managed Kubernetes cluster on Microsoft Azure using Terraform and kubeadm.

## Architecture

```text
                    Internet
                       |
                Azure Public IPs
                       |
          +------------+------------+
          |                         |
     Controller                  Worker1
     2 vCPU / 4 GB              2 vCPU / 4 GB
          |                         |
          +---------- VNet ----------+
                       |
                  Kubernetes
                   kubeadm
                       |
                 containerd
                       |
                   Flannel
````

## What Terraform Creates

Terraform creates:

* Azure Resource Group
* Virtual Network
* Subnet
* Controller VM
* Worker1 VM
* Controller Public IP
* Worker1 Public IP
* Controller NIC
* Worker1 NIC
* Controller NSG
* Worker NSG

Kubernetes is installed using:

* kubeadm
* kubelet
* kubectl
* containerd
* Flannel

---

# Prerequisites

Install:

* Azure CLI
* Terraform >= 1.6
* Git
* SSH key

## Azure CLI

Windows:

```powershell
winget install --exact --id Microsoft.AzureCLI
```

Check:

```powershell
az version
```

Reset Azure CLI session if required:

```powershell
az account clear
```

For Windows authentication:

```powershell
az config set core.enable_broker_on_windows=false
```

Restart VS Code if you are using it.

Login:

```powershell
az login
```

Check your subscription:

```powershell
az account show --query "{subscriptionId:id,tenantId:tenantId,name:name}" -o table
```

Set the required subscription:

```powershell
az account set --subscription "<SUBSCRIPTION_ID>"
```

## Terraform

Check:

```powershell
terraform --version
```

---

# SSH Key Setup

ssh-keygen -t ed25519 -C "azureuser"

If your SSH key is stored in Windows and you are using WSL:

```bash

mkdir -p ~/.ssh

cp /mnt/c/Users/dev/.ssh/id_ed25519 ~/.ssh/id_ed25519
cp /mnt/c/Users/dev/.ssh/id_ed25519.pub ~/.ssh/id_ed25519.pub

# yha apna ptha dena hai apne c drive ka

chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub


```

---

# Configuration

Create your variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Example:

```hcl
location            = "eastus"
resource_group_name = "hireflow-k8s-rg"

controller_name = "controller"
worker1_name    = "worker1"

vm_size = "Standard_D2als_v7"

admin_username      = "azureuser"
ssh_public_key_path = "~/.ssh/id_ed25519.pub"

admin_source_cidr = "YOUR_PUBLIC_IP/32"
```

For a temporary lab you can use:

```hcl
admin_source_cidr = "0.0.0.0/0"
```

For better security, use your actual public IP with `/32`.

---

# Deploy

Initialize Terraform:

```bash
terraform init
```

Format:

```bash
terraform fmt
```

Validate:

```bash
terraform validate
```

Review the infrastructure:

```bash
terraform plan
```

Create everything:

```bash
terraform apply
```

Confirm:

```text
yes
```

---

# Connect to Controller

After Terraform finishes, get the IP:

```bash
terraform output controller_public_ip
```

SSH:

```bash
ssh -i ~/.ssh/id_ed25519 azureuser@<CONTROLLER_PUBLIC_IP>
```

Example:

```bash
ssh -i ~/.ssh/id_ed25519 azureuser@20.39.61.124
```

> Use the private key `id_ed25519`, not `id_ed25519.pub`.

---

# Verify Kubernetes

On the controller:

```bash
kubectl get nodes
```

Expected:

```text
NAME         STATUS   ROLES
controller   Ready    control-plane
worker1      Ready    <none>
```

Check all pods:

```bash
kubectl get pods -A
```

Check services:

```bash
kubectl get svc -A
```

Check detailed node information:

```bash
kubectl get nodes -o wide
```

---

# Kubernetes Components

The bootstrap scripts install and configure:

```text
Controller
├── kubeadm
├── kubelet
├── kubectl
├── containerd
└── Flannel

Worker
├── kubeadm
├── kubelet
├── containerd
└── Flannel
```

---

# Network Model

## Controller NSG

Allows:

```text
SSH             22
Kubernetes API  6443
etcd            2379-2380
kubelet         10250
controller      10257
scheduler       10259
VNet traffic
```

## Worker NSG

Allows:

```text
SSH             22
kubelet         10250
HTTP            80
HTTPS           443
NodePort        30000-32767
VNet traffic
```

This is a **lab configuration**.

For production:

* Restrict SSH access
* Avoid public IPs where possible
* Restrict Kubernetes API access
* Avoid exposing NodePorts unnecessarily
* Use private networking
* Add proper monitoring and security controls

---

# Destroy Everything

When finished:

```bash
terraform destroy
```

Confirm:

```text
yes
```

Terraform will remove the infrastructure it manages, including:

```text
Resource Group
├── Controller VM
├── Worker1 VM
├── Public IPs
├── NICs
├── NSGs
├── VNet
├── Subnet
└── Disks
```

Verify the resource group is gone:

```bash
az group show --name hireflow-k8s-rg
```

If Terraform destroyed it successfully, Azure should report that the resource group does not exist.

---

# Recreate the Cluster

After destruction, simply run:

```bash
terraform apply
```

Terraform will create the infrastructure again from scratch.

---

# Project Flow

```text
terraform apply
        |
        v
Azure Infrastructure
        |
        v
Controller + Worker1
        |
        v
kubeadm
        |
        v
Kubernetes Cluster
        |
        v
Flannel CNI
        |
        v
Ready Nodes
```

Destroy:

```text
terraform destroy
        |
        v
Azure Infrastructure Removed
```

Rebuild:

```text
terraform apply
        |
        v
Fresh Kubernetes Cluster
```

---

## Important

Do not commit sensitive files:

```text
terraform.tfvars
*.pem
*.key
id_ed25519
id_rsa
```

Keep `terraform.tfvars.example` in GitHub, but keep your real `terraform.tfvars` local.

```
```
