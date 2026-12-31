# Azure Secure Baseline
![Terraform checks](https://github.com/Walid-Nooh/azure-secure-baseline/actions/workflows/terraform.yml/badge.svg)
A secure Azure network, defined in Terraform and repeatable from code. The app subnet accepts SSH from the management subnet only, and all other inbound traffic is denied.

I first built it by hand to understand each part, then rebuilt it as code, checked the rules, destroyed it and recreated it from scratch.

**Skills shown:** Terraform, Azure networking, network security groups, Azure Storage, GitHub Actions, Checkov, Azure CLI, Git

## Architecture

```mermaid
flowchart LR
    other["Any other source"]
    subgraph vnet["vnet-baseline (10.0.0.0/16)"]
        mgmt["snet-mgmt<br/>10.0.2.0/24<br/>nsg-mgmt"]
        app["snet-app<br/>10.0.1.0/24<br/>nsg-app"]
    end
    mgmt -->|"TCP 22 allowed"| app
    other -.->|"denied"| app
```

| Resource | Name | Purpose |
|---|---|---|
| Resource group | `rg-secure-baseline` | Holds everything in the project (UK South) |
| Virtual network | `vnet-baseline` | Private network, `10.0.0.0/16` |
| Subnet | `snet-app` | Application tier, `10.0.1.0/24` |
| Subnet | `snet-mgmt` | Management tier, `10.0.2.0/24` |
| Network security group | `nsg-app` | Custom rules for the app subnet |
| Network security group | `nsg-mgmt` | Azure default rules for the management subnet |

Each NSG is attached to its own subnet. With the two attachments, Terraform manages 8 resources.

## Security design

Inbound rules on `nsg-app`:

| Priority | Name | Action | Port | Source |
|---|---|---|---|---|
| 100 | Allow-From-Mgmt | Allow | TCP 22 (SSH) | `10.0.2.0/24` |
| 4000 | Deny-All-Inbound | Deny | Any | Any |

Rules are checked from the lowest priority number upwards, and the first match wins.

**Why add a deny rule when Azure already has one?** Azure's default rules allow all traffic inside the virtual network. Without `Deny-All-Inbound`, the management subnet could reach the app subnet on any port, not just SSH.

## How I checked it

- Inspected the deployed NSG rules with Azure CLI
- Destroyed the environment and rebuilt it from code (8 resources added)
- Moved fixed values into variables, then confirmed `terraform plan` reported `No changes`

To inspect the rules yourself:

```powershell
az network nsg rule list --resource-group rg-secure-baseline --nsg-name nsg-app --output table
```

There is no VM yet, so these checks cover the configuration rather than live traffic.
## Pipeline

Every pull request runs a GitHub Actions workflow (`.github/workflows/terraform.yml`):

| Step | What it checks |
|---|---|
| `terraform fmt -check` | Code follows Terraform's standard formatting |
| `terraform init -backend=false` | Providers download, without needing Azure access |
| `terraform validate` | The configuration is valid |
| Checkov | Known risky settings, such as SSH or RDP open to the internet |

The workflow can only read the repository. Changes reach `main` through pull requests, and the checks must pass before merging.

**Checkov result:** 50 passed, 0 failed. A pass doesn't cover everything. Checkov can't see missing controls (there are no NSG flow logs yet), changes made outside Terraform, or whether a rule matches the intended design.
## How to use

You need an Azure subscription, [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) and [Terraform](https://developer.hashicorp.com/terraform/install) 1.x. The project uses the `hashicorp/azurerm` provider, `~> 4.0`.

```powershell
az login
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
az provider register --namespace Microsoft.Network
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

The outputs are the resource group name, the VNet name, and the app and management subnet IDs.

## Design notes

- **Provider registration:** the provider block sets `resource_provider_registrations = "none"`. Automatic registration of unused Azure services was slow on a new subscription, so `Microsoft.Network` is registered separately.
- **State:** stored in a private Azure Storage account, in its own resource group so `terraform destroy` can't remove it. Access uses Entra ID sign-in with shared keys disabled, and versioning keeps older copies. To run your own copy, change the storage account name in `backend.tf`.
- **Subscription ID:** passed through an environment variable, not stored in the code.
- **Cost:** the network resources are free to run. State storage costs pennies a month.

## Roadmap

- [x] Remote state in Azure Storage
- [ ] GitHub Actions pipeline: format, validate, security scan and plan on each pull request, with approval before apply
- [ ] Reusable network module with `terraform test`
- [ ] Azure Policy and Log Analytics
- [ ] Private Linux VM with no public IP