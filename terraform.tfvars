location            = "eastus"
resource_group_name = "hireflow-k8s-rg"

controller_name = "controller"
worker1_name    = "worker1"

vm_size = "Standard_D2als_v7"

admin_username      = "azureuser"
ssh_public_key_path = "~/.ssh/id_ed25519.pub"

admin_source_cidr = "0.0.0.0/0"