# Azure Infrastructure with Terraform (`azure_antigravity`)

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.0-7B42BC?logo=terraform&logoColor=white)
![Azure](https://img.shields.io/badge/Microsoft%20Azure-azurerm%20~%3E%204.0-0078D4?logo=microsoftazure&logoColor=white)
![IaC](https://img.shields.io/badge/Infrastructure%20as%20Code-Structured%20Modules-2EA44F)

A structured, step-by-step **Infrastructure as Code (IaC)** repository for provisioning and managing Microsoft Azure resources using **Terraform**. Each numbered directory represents a progressive stage—from foundational hardcoded configurations to parameterized, modular, production-ready deployments—paired with detailed documentation and visual diagrams.

---

## Architecture & Workflow Overview

```mermaid
flowchart LR
    Code["Terraform Config (.tf)"] --> Init["terraform init"]
    Init --> Plan["terraform plan"]
    Plan --> Apply["terraform apply"]
    Apply --> Azure["Microsoft Azure Subscription"]
```

---

## Repository Structure

| Step | Directory | Description | Documentation |
| :--- | :--- | :--- | :--- |
| **01** | [`1_hardcoded_rg_code/`](./1_hardcoded_rg_code) | Baseline `azurerm` provider setup and hardcoded Azure Resource Group (`rg-antigravity-dev` in `East US`) | [NOTES.md](./1_hardcoded_rg_code/NOTES.md) |
| **02** | [`2_variables_and_outputs/`](./2_variables_and_outputs) | Parameterized Resource Group using `variables.tf` and `outputs.tf` (`rg-antigravity-step2-dev` in `East US`) | [NOTES.md](./2_variables_and_outputs/NOTES.md) |

---

## Prerequisites

- [Terraform CLI](https://developer.hashicorp.com/terraform/install) installed
- [Azure CLI (`az`)](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) installed and authenticated (`az login`)
- An active Microsoft Azure Subscription

---

## Quick Start

Navigate into any numbered step directory and run the standard Terraform lifecycle:

```bash
cd 1_hardcoded_rg_code

# 1. Initialize providers and lockfile
terraform init

# 2. Preview execution plan
terraform plan

# 3. Provision resources in Azure
terraform apply
```

To clean up provisioned resources when finished:

```bash
terraform destroy
```

---

## Security & Best Practices

- **State & Cache Exclusion**: Local `.terraform/` directories, `*.tfstate` files, and `*.tfvars` files are excluded from version control via `.gitignore`.
- **Provider Version Locking**: `.terraform.lock.hcl` is committed to ensure consistent provider versions across environments.
- **Credentials**: Prefer environment variables (`ARM_SUBSCRIPTION_ID`) or Azure CLI authentication over committing sensitive identifiers in `.tf` files.
