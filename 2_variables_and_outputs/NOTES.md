# Step 2: Variables & Outputs (`2_variables_and_outputs/`)

## 1. Step Title & Goal

**Step 2: Variables & Outputs** refactors the hardcoded Step 1 configuration into a flexible, parameterized Terraform setup. Its goal is to separate configuration inputs (`variables.tf`) and deployment outputs (`outputs.tf`) from the core resource definition (`main.tf`) while provisioning `rg-antigravity-step2-dev` in `East US`.

This step builds on [`1_hardcoded_rg_code/`](../1_hardcoded_rg_code) by eliminating hardcoded resource names and regions from `main.tf` and exposing created resource attributes after `terraform apply`.

---

## 2. Folder Structure

```text
2_variables_and_outputs/
├── .terraform/            # Local provider plugin cache (created by terraform init)
├── .terraform.lock.hcl    # Dependency lock file pinning azurerm v4.81.0
├── main.tf                # Resource Group definition referencing input variables
├── outputs.tf             # Exposes Resource Group ID, name, and location after apply
├── provider.tf            # Terraform settings and AzureRM provider configuration
├── terraform.tfstate      # Local state file tracking the deployed Resource Group
├── variables.tf           # Input variable declarations with types and defaults
└── NOTES.md               # Documentation for this step
```

---

## 3. Code & Configuration Breakdown

### `provider.tf`

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "56e71db8-****-****-****-********adfa"
}
```

- Keeps the same `hashicorp/azurerm` (`~> 4.0`) provider configuration as Step 1 (`subscription_id` masked above for security).

### `variables.tf`

```hcl
variable "rg_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "rg-antigravity-step2-dev"
}

variable "location" {
  description = "Azure region where the Resource Group will be created"
  type        = string
  default     = "East US"
}
```

- **`rg_name` & `location`**:
  - `type = string` enforces string inputs.
  - `default` provides fallback values (`"rg-antigravity-step2-dev"` and `"East US"`) when no override is supplied via `.tfvars`, `-var`, or `TF_VAR_*` environment variables.

### `main.tf`

```hcl
resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
}
```

- References `var.rg_name` and `var.location` instead of hardcoded strings.
- The local resource block label remains `rg` (`azurerm_resource_group.rg`).

### `outputs.tf`

```hcl
output "resource_group_id" {
  description = "The ID of the created Azure Resource Group"
  value       = azurerm_resource_group.rg.id
}

output "resource_group_name" {
  description = "The name of the created Azure Resource Group"
  value       = azurerm_resource_group.rg.name
}

output "resource_group_location" {
  description = "The location of the created Azure Resource Group"
  value       = azurerm_resource_group.rg.location
}
```

- Exposes computed attributes (`id`, `name`, `location`) from `azurerm_resource_group.rg` in the terminal after `terraform apply` (and makes them available to downstream modules or `terraform output`).

---

## 4. Visual Diagrams

### Variable & Output Data Flow

```mermaid
flowchart LR
    Vars["variables.tf (rg_name, location)"] --> Main["main.tf (azurerm_resource_group.rg)"]
    Main --> Azure["Azure Resource Group (rg-antigravity-step2-dev)"]
    Azure --> Out["outputs.tf (id, name, location)"]
```

### Execution Workflow

```mermaid
flowchart LR
    A["Write Config (provider, variables, main, outputs)"] --> B["terraform init"]
    B --> C["terraform plan"]
    C --> D["terraform apply"]
    D --> E["Resource Group Created + Outputs Printed"]
```

### Azure Architecture

```mermaid
flowchart TD
    Sub["Azure Subscription (56e71db8-****-****-****-********adfa)"] --> RG["Resource Group: rg-antigravity-step2-dev (eastus)"]
```

---

## 5. Commands & Outcomes

| Command | Purpose | Observed Outcome |
| :--- | :--- | :--- |
| `terraform init` | Initialize working directory and download providers | Installed `hashicorp/azurerm` (`v4.81.0`, matching `~> 4.0`), created `.terraform/` and `.terraform.lock.hcl`. |
| `terraform plan` | Preview infrastructure and output changes | Planned `+1 to add, 0 to change, 0 to destroy` plus 3 outputs (`resource_group_id`, `resource_group_location`, `resource_group_name`). |
| `terraform apply -auto-approve` | Provision Resource Group and print outputs | Created `rg-antigravity-step2-dev` in `eastus` and printed all 3 output values. |

---

## 6. Key Takeaways

- **Why Variables Matter**: Separating inputs from resource definitions lets you reuse the exact same `main.tf` across `dev`, `staging`, and `prod` without editing resource code.
- **Variable Precedence**: Default values in `variables.tf` are used only when no higher-precedence value is passed via `terraform.tfvars`, `-var` CLI flags, or `TF_VAR_<name>` environment variables.
- **Why Outputs Matter**: `outputs.tf` surfaces key attributes (like Resource IDs or IPs) right after deployment and enables passing data between Terraform modules.
- **What Improves in the Next Step**: Override defaults using `terraform.tfvars` or environment variables, and add core Azure resources (such as a Virtual Network, Subnet, or Storage Account) inside the Resource Group.

---

## 7. Points to Remember

- **Resource block label vs. Variable name**: In `resource "azurerm_resource_group" "rg"`, `rg` is the **local Terraform resource label** (used in references like `azurerm_resource_group.rg.id`), whereas `var.rg_name` and `var.location` are **input variable references** defined in `variables.tf`.
- **Terraform auto-loads all `.tf` files**: Terraform automatically merges every `.tf` file in the current directory (`provider.tf`, `variables.tf`, `main.tf`, `outputs.tf`)—you do not need to import them manually.
- **Variable precedence (lowest to highest)**:
  1. `default` in `variables.tf`
  2. `TF_VAR_<name>` environment variables
  3. `terraform.tfvars` / `terraform.tfvars.json`
  4. `*.auto.tfvars`
  5. `-var` or `-var-file` CLI flags (highest)
- **Outputs are evaluated after `apply`**: Known attributes like `name` and `location` appear in `plan`, while cloud-generated attributes like `id` show `(known after apply)` until `terraform apply` completes.

---

## 8. Interview Questions & Answers

1. **Q: How does Terraform know about `variables.tf` and `outputs.tf` without explicit imports?**
   - **A:** Terraform loads all `.tf` files in the root working directory as a single combined configuration, regardless of filename. Splitting into `provider.tf`, `variables.tf`, `main.tf`, and `outputs.tf` is a best-practice convention for readability.

2. **Q: In `azurerm_resource_group.rg.id`, what does `.rg` refer to?**
   - **A:** `azurerm_resource_group` is the resource type, `rg` is the local resource name (block label) declared in `main.tf`, and `.id` is an exported attribute of that resource returned by Azure after creation.

3. **Q: What is the order of variable precedence in Terraform?**
   - **A:** From lowest to highest: `default` in `variables.tf` → `TF_VAR_*` environment variables → `terraform.tfvars` → `*.auto.tfvars` → `-var` / `-var-file` CLI flags.

4. **Q: What are the two main uses of `output` blocks in Terraform?**
   - **A:** (1) Printing key resource attributes (like Resource IDs, endpoints, or IPs) in the CLI after `terraform apply` (or via `terraform output`), and (2) Exposing values from a child module to a parent module or across workspaces via `terraform_remote_state`.

5. **Q: How can you pass sensitive values without hardcoding them in `variables.tf` or committing `.tfvars`?**
   - **A:** Mark the variable `sensitive = true` in `variables.tf` and supply its value at runtime using `TF_VAR_<name>` environment variables, `-var` flags in CI/CD secrets, or a key vault data source—while keeping `*.tfvars` in `.gitignore`.

