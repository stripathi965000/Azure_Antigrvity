# Step 1: Hardcoded Resource Group (`1_hardcoded_rg_code/`)

## 1. Step Title & Goal

**Step 1: Hardcoded Resource Group** establishes the foundational Terraform workflow for Microsoft Azure. Its goal is to configure the `azurerm` provider and provision a single Azure Resource Group (`rg-antigravity-dev`) in `East US` using directly hardcoded values in `provider.tf` and `main.tf`.

As the first numbered folder (`1_*`), this step serves as the baseline before introducing variables, `.tfvars` files, outputs, or multi-resource architectures in subsequent steps.

---

## 2. Folder Structure

```text
1_hardcoded_rg_code/
├── .terraform/            # Local provider plugin cache (created by terraform init)
├── .terraform.lock.hcl    # Dependency lock file pinning azurerm v4.81.0
├── main.tf                # Resource definition for the Azure Resource Group
├── provider.tf            # Terraform settings and AzureRM provider configuration
├── terraform.tfstate      # Local state file tracking the deployed Resource Group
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

- **`terraform` / `required_providers` block**:
  - Declares the `azurerm` provider from the official HashiCorp registry (`hashicorp/azurerm`).
  - `version = "~> 4.0"` uses the pessimistic constraint operator, allowing any `4.x` release (`>= 4.0.0`, `< 5.0.0`) while preventing accidental upgrades to a breaking `5.0` major release.
- **`provider "azurerm"` block**:
  - `features {}` is mandatory in the AzureRM provider (even when empty) to configure provider-level resource behaviors.
  - `subscription_id` explicitly targets the Azure subscription (masked above for security). In AzureRM v4.x, specifying a subscription ID is required either in the provider block or via the `ARM_SUBSCRIPTION_ID` environment variable.

### `main.tf`

```hcl
resource "azurerm_resource_group" "rg" {
  name     = "rg-antigravity-dev"
  location = "East US"
}
```

- **`resource "azurerm_resource_group" "rg"`**:
  - Resource type: `azurerm_resource_group` (manages an Azure Resource Group).
  - Local Terraform name: `rg` (referenced internally as `azurerm_resource_group.rg`).
- **`name = "rg-antigravity-dev"`**: Hardcodes the Resource Group name following a `<type>-<project>-<env>` naming convention.
- **`location = "East US"`**: Hardcodes the Azure region. Azure normalizes `"East US"` to `"eastus"` in the deployed state (`terraform.tfstate`).

*(No `.tfvars` or `variables.tf` files are present in this step.)*

---

## 4. Visual Diagrams

### Execution Workflow

```mermaid
flowchart LR
    A["Write Config (provider.tf, main.tf)"] --> B["terraform init"]
    B --> C["terraform plan"]
    C --> D["terraform apply"]
    D --> E["Azure Resource Group Provisioned"]
```

### Azure Architecture

```mermaid
flowchart TD
    Sub["Azure Subscription (56e71db8-****-****-****-********adfa)"] --> RG["Resource Group: rg-antigravity-dev (eastus)"]
```

---

## 5. Commands & Outcomes

| Command | Purpose | Observed Outcome |
| :--- | :--- | :--- |
| `terraform init` | Initialize working directory and download providers | Downloaded `hashicorp/azurerm` (`4.81.0`, matching `~> 4.0`), created `.terraform/` and `.terraform.lock.hcl`. |
| `terraform plan` | Preview infrastructure changes before applying | Planned creation of `azurerm_resource_group.rg` (`+1 to add, 0 to change, 0 to destroy`). |
| `terraform apply` | Provision resources in Azure | Created `azurerm_resource_group.rg` (`rg-antigravity-dev` in `eastus`) and wrote `terraform.tfstate` (Terraform `1.16.0`, `serial: 1`). |

---

## 6. Key Takeaways

- **Best Practices**:
  - Always pin provider major versions (`~> 4.0`) and commit `.terraform.lock.hcl` to version control so team members use the exact same provider version (`4.81.0`).
  - Use a consistent resource naming convention such as `rg-<workload>-<environment>` (`rg-antigravity-dev`).
- **Common Pitfalls**:
  - **Hardcoding `subscription_id` in `.tf` files**: Exposes subscription identifiers in source control and makes the configuration tied to a single account. Prefer `ARM_SUBSCRIPTION_ID` or input variables.
  - **Hardcoding resource names and regions**: Prevents reusing the same configuration across `dev`, `staging`, and `prod` environments without editing source code.
  - **Committing state or cache files**: `.terraform/` and `terraform.tfstate` should be excluded via `.gitignore` (and state should be moved to a remote backend like Azure Storage for team workflows).
  - **Missing resource tags**: Adding `tags` (e.g., `environment`, `owner`) improves cost tracking and governance.
- **What Improves in the Next Step**:
  - Extract hardcoded values (`name`, `location`, and `subscription_id` if needed) into `variables.tf` and `.tfvars` files so the configuration becomes reusable across environments.

---

## 7. Points to Remember

- **`features {}` is mandatory**: The `provider "azurerm"` block will fail validation without `features {}`, even if it is left empty.
- **`subscription_id` placement**: It belongs directly inside `provider "azurerm" { ... }` (either above or below `features {}`), **not** inside `features {}`.
- **`.terraform/` vs `.terraform.lock.hcl`**: Never commit `.terraform/` (large binaries) or `terraform.tfstate` (sensitive state), **always** commit `.terraform.lock.hcl` to lock provider versions.
- **Pessimistic version constraint (`~> 4.0`)**: Allows minor/patch updates (`4.x`) while blocking breaking major upgrades (`5.0`).
- **Location normalization**: `"East US"` in HCL is normalized to `"eastus"` by Azure in `terraform.tfstate`.

---

## 8. Interview Questions & Answers

1. **Q: Why is the `features {}` block required in the `azurerm` provider?**
   - **A:** It configures provider-level behaviors (such as Key Vault purge protection or Resource Group deletion behavior when non-empty). Even when using all default behaviors, `azurerm` requires `features {}` to be explicitly declared.

2. **Q: What happens during `terraform init`, `terraform plan`, and `terraform apply`?**
   - **A:** `init` initializes the backend and downloads provider plugins into `.terraform/` while creating `.terraform.lock.hcl`. `plan` compares the `.tf` configuration against `terraform.tfstate` and the live Azure API to preview changes without modifying infrastructure. `apply` executes the plan and updates `terraform.tfstate`.

3. **Q: Why should `terraform.tfstate` NOT be pushed to a public GitHub repository?**
   - **A:** State files store resource IDs, metadata, and sometimes sensitive attributes (keys, connection strings, passwords) in plaintext. For team or production workflows, use a remote backend (like Azure Storage) with encryption and state locking.

4. **Q: What is the difference between `.terraform.lock.hcl` and `.terraform/`?**
   - **A:** `.terraform/` is a local cache containing downloaded provider binaries and should be gitignored. `.terraform.lock.hcl` records exact provider versions and checksums and should be committed so every developer and CI/CD pipeline installs the exact same provider version.

5. **Q: Why is hardcoding values in `main.tf` discouraged in real-world projects?**
   - **A:** Hardcoded names, regions, and subscription IDs prevent reusing the same code across `dev`, `staging`, and `prod` environments and increase the risk of exposing account-specific IDs in source control.

