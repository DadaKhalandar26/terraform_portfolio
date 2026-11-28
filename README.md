# terraform_portfolio

Infrastructure-as-Code labs for cloud networking, written in Terraform.
Two independent stacks: a multi-region **Azure** hub of peered VNets with Windows and Linux VMs, and a minimal **GCP** VPC + compute instance.

> Lab / learning environment. Not production-hardened — see [Known limitations](#known-limitations).

## Repository layout

```
.
├── azure/
│   ├── providers.tf          # azurerm >= 4.79, Terraform >= 1.12.2
│   ├── main.tf               # Resource group RG1 (adopted via an import block)
│   ├── network.tf            # 2 VNets, subnets, NSGs, bidirectional peering, public IP
│   ├── virtual_machines.tf   # Windows Server 2022 VM + Ubuntu 24.04 VM
│   ├── storage_accounts.tf   # Boot-diagnostics storage account (GRS)
│   ├── variables.tf          # Image catalog, size presets, sensitive inputs
│   └── output.tf             # VM private IPs
└── gcp/
    ├── providers.tf          # google >= 7.38, service-account impersonation
    └── main.tf               # Custom VPC + e2-micro Debian 11 instance
```

## Azure stack

```
            RG1
 ┌──────────────────────────┐        ┌──────────────────────────┐
 │ terraform_vnet  (East US)│        │ test_vnet       (West US)│
 │ 10.0.0.0/16              │◄──────►│ 10.1.0.0/16              │
 │  └ terraform-subnet1     │ VNet   │  └ test-subnet1          │
 │     10.0.1.0/24  + NSG   │ peering│     10.1.1.0/24  + NSG   │
 │      └ VM1 Windows 2022  │        │      └ VM2 Ubuntu 24.04  │
 │        (public IP)       │        │        (boot diag → SA)  │
 └──────────────────────────┘        └──────────────────────────┘
```

| Resource | Details |
|---|---|
| Resource group | `RG1` (West US), brought under management with a Terraform `import` block |
| VNets | `terraform_vnet` 10.0.0.0/16 (East US), `test_vnet` 10.1.0.0/16 (West US), custom DNS servers |
| Subnets + NSGs | One /24 per VNet, each associated with its own network security group |
| Peering | Global VNet peering in both directions |
| VM1 | Windows Server 2022, `Standard_D2s_v3`, static public IP |
| VM2 | Ubuntu 24.04 LTS, `Standard_D2s_v3`, boot diagnostics to a storage account |
| Outputs | `VM1_IP_Address`, `VM2_IP_Address` (private IPs) |

**Security rules (least privilege):**

| NSG | Inbound allowed | Everything else |
|---|---|---|
| `terraform-security-group` (VM1) | RDP `3389/tcp` only from `admin_source_cidrs` (validated: `0.0.0.0/0` is rejected) | Azure default `DenyAllInBound` |
| `test-security-group` (VM2) | SSH `22/tcp` only from `VirtualNetwork` — VM2 has no public IP | Azure default `DenyAllInBound` |

Traffic between the peered VNets uses Azure's default `AllowVnetInBound` rule.

**Reusable inputs** (`variables.tf`): an image catalog keyed by friendly name (`ubuntu_2404`, `ubuntu_2204`, `windows_2022`, `rhel_9`) and VM size presets (`small` / `medium` / `large`), so resources never hard-code SKUs.

## GCP stack

An auto-mode VPC (`terraform-network`) and an `e2-micro` Debian 11 instance with an ephemeral external IP, deployed in `asia-south2` by default. Authentication uses **service-account impersonation** instead of a downloaded key file. Project, service account, region and zone are all input variables — nothing account-specific is committed.

## Usage

Requirements: Terraform >= 1.12.2, and `az login` (Azure) or `gcloud auth application-default login` (GCP).

```bash
cd azure
cat > terraform.tfvars <<'EOF'      # git-ignored
subscription_id   = "<your-subscription-id>"
vm_admin_username = "<admin-user>"
vm_admin_password = "<strong-password>"
storage_name      = "<globally-unique-suffix>"
admin_source_cidrs = ["<your-public-ip>/32"]
EOF

terraform init
terraform plan -out plans/azure.tfplan
terraform apply plans/azure.tfplan
terraform destroy          # tear down when finished
```

Secrets are declared `sensitive = true` and supplied only through `terraform.tfvars` or `TF_VAR_*` environment variables. `.gitignore` excludes `*.tfvars`, `*.tfstate*`, `.terraform`, `plans/` and `ssh-keys/`.

For GCP:

```bash
cd gcp
cat > terraform.tfvars <<'EOF'      # git-ignored
project_id                  = "<your-project-id>"
impersonate_service_account = "<sa-name>@<your-project-id>.iam.gserviceaccount.com"
# region = "asia-south2"            # optional overrides
# zone   = "asia-south2-a"
EOF

terraform init && terraform plan -out plans/gcp.tfplan && terraform apply plans/gcp.tfplan
```

## Known limitations

- VMs use password authentication; SSH keys / Azure Bastion would be preferred.
- State is local; a remote backend (Azure Storage / GCS) with locking is the next step.

## Roadmap

- Move to SSH-key auth / Azure Bastion
- Remote state backend with locking
- Split into reusable modules (network, compute)
- CI: `terraform fmt -check`, `validate` and `tflint` on every push
