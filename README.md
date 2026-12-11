# Azure Secure Baseline

A small, secure Azure network built entirely with Terraform. It is a portfolio project to practise infrastructure as code, Azure networking and basic network security.

## What it builds

| Resource | Name | Purpose |
|---|---|---|
| Resource group | `rg-secure-baseline` | Container for everything in the project (UK South) |
| Virtual network | `vnet-baseline` | Private network, `10.0.0.0/16` |
| Subnet | `snet-app` | Application tier, `10.0.1.0/24` |
| Subnet | `snet-mgmt` | Management tier, `10.0.2.0/24` |
| Network security group | `nsg-app` | Firewall rules for the app subnet |
| Network security group | `nsg-mgmt` | Default rules for the management subnet |

Each NSG is attached to its own subnet.

## Security design

`nsg-app` only accepts inbound traffic from the management subnet:

| Priority | Name | Action | Port | Source |
|---|---|---|---|---|
| 100 | Allow-From-Mgmt | Allow | TCP 22 (SSH) | `10.0.2.0/24` |
| 4000 | Deny-All-Inbound | Deny | Any | Any |

Rules are checked from the lowest priority number upwards, and the first match wins. SSH from the management subnet is allowed, and all other inbound traffic to the app subnet is denied.

## Requirements

- An Azure subscription
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- [Terraform](https://developer.hashicorp.com/terraform/install) 1.x
- Provider: `hashicorp/azurerm` `~> 4.0`

## How to use

```powershell
az login
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
terraform init
terraform validate
terraform plan
terraform apply
```

To remove everything:

```powershell
terraform destroy
```

## Variables

| Variable | Default | Purpose |
|---|---|---|
| `resource_group_name` | `rg-secure-baseline` | Name of the resource group |
| `location` | `uksouth` | Azure region |
| `vnet_address_space` | `["10.0.0.0/16"]` | Address space of the VNet |
| `app_subnet_prefix` | `10.0.1.0/24` | App subnet range |
| `mgmt_subnet_prefix` | `10.0.2.0/24` | Management subnet range, and the only source allowed to SSH to the app subnet |

## Outputs

The configuration outputs the resource group name, VNet name, and the app and management subnet IDs.

## Notes

- The provider block sets `resource_provider_registrations = "none"`. This skips automatic registration of unused Azure services, which was slow on a new subscription. `Microsoft.Network` must already be registered.
- The state file is stored locally and is excluded from Git. A team setup would use remote state.
- Everything in this project is free to run. Gateways, firewalls, public IPs and VMs are not free, and are not part of this project.
- The subscription ID is passed through an environment variable and is not stored in the code.

## What I learned

- Writing and reading Terraform plans before applying
- How Terraform builds resources in dependency order
- How NSG priorities and rules work
- Rebuilding a manually built environment as code