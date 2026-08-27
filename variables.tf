variable "location" {
  type    = string
  default = "eastus"
}

variable "resource_group_name" {
  type    = string
  default = "hireflow-k8s-rg"
}

variable "vnet_name" {
  type    = string
  default = "hireflow-k8s-vnet"
}

variable "subnet_name" {
  type    = string
  default = "kubernetes-subnet"
}

variable "vnet_address_space" {
  type    = list(string)
  default = ["10.20.0.0/16"]
}

variable "subnet_address_prefixes" {
  type    = list(string)
  default = ["10.20.1.0/24"]
}

variable "controller_name" {
  type    = string
  default = "controller"
}

variable "worker1_name" {
  type    = string
  default = "worker1"
}

variable "vm_size" {
  type    = string
  default = "Standard_D2als_v7"
}

variable "admin_username" {
  type    = string
  default = "azureuser"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "admin_source_cidr" {
  description = "Your public IP in CIDR form, e.g. 49.36.10.20/32"
  type        = string
}

variable "os_disk_size_gb" {
  type    = number
  default = 30
}

variable "tags" {
  type = map(string)

  default = {
    project     = "hireflow"
    environment = "lab"
    managed_by  = "terraform"
    kubernetes  = "kubeadm"
  }
}