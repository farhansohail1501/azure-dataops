# azure-dataops

A personal practice project: Azure infrastructure and a Databricks data job, built and deployed entirely through code and CI/CD pipelines.

I built it to get hands-on with Terraform, Azure DevOps, GitHub Actions and Azure Databricks from end to end. Every piece goes through a pull request, a plan, an approval and then an apply.

---

## Architecture

```mermaid
flowchart LR
    dev[Developer] -->|pull request| repo[GitHub repo<br/>azure-dataops]

    repo --> ado_infra[Azure DevOps<br/>infra pipeline]
    repo --> gha[GitHub Actions<br/>terraform.yml]
    repo --> ado_dbx[Azure DevOps<br/>Databricks pipeline]

    ado_infra -->|OIDC, no secrets| tf[Terraform]
    gha -->|OIDC, no secrets| tf
    tf --> state[(Remote state<br/>Blob Storage)]

    subgraph azure[Azure: rg-dataops-dev]
        net[VNet + subnets + NSGs]
        adls[ADLS Gen2<br/>bronze / silver / gold]
        kv[Key Vault]
        ac[Access connector<br/>managed identity]
        dbw[Databricks workspace<br/>cluster policy + secret scope]
        budget[Budget alert]
    end

    tf --> net & adls & kv & ac & dbw & budget

    ado_dbx -->|unit tests, then bundle deploy| dbw
    dbw -->|clean_bills job| silver[(silver.bills_clean)]
    adls -->|bronze CSV| dbw
    kv -->|secret scope| dbw
    ac -->|Storage Blob Data Contributor| adls
```

---

## What's inside

```
azure-dataops/
├── .github/workflows/terraform.yml   GitHub Actions: plan on PR, apply on manual run + approval
├── pipeline/
│   ├── infra-pipeline.yml            Azure DevOps: plan dev + prod, apply with approvals
│   └── databricks-pipeline.yml       Azure DevOps: tests, bundle validate, deploy, run
├── infra/                            Terraform
│   ├── main.tf                       Providers, shared tags, network + data modules
│   ├── databricks.tf                 Cluster policy, Key Vault role, secret scope
│   ├── cost.tf                       Monthly budget with actual + forecast alerts
│   ├── moved.tf                      Moved blocks from the refactor into modules
│   ├── envs/dev.tfvars, prod.tfvars  Values per environment
│   └── modules/
│       ├── network/                  VNet, subnets, NSGs
│       └── data/                     ADLS, Key Vault, access connector, Databricks
├── databricks.yml                    Databricks asset bundle: the job definition
├── src/
│   ├── clean_bills.py                Bronze CSV -> silver table
│   └── check_silver.py               Data check after each run
├── tests/test_clean_bills.py         Unit test with fake messy rows
├── scripts/find_untagged.py          Lists resources missing an owner tag
└── data/bills_raw.csv                Sample messy input
```

---

## The four pipelines

| Pipeline | Runs on | What it does |
|---|---|---|
| **Infra (Azure DevOps)** | Pull request, then merge to main | `fmt`, `validate`, `plan` for dev and prod. After merge, applies dev and prod, each behind an environment approval |
| **Terraform (GitHub Actions)** | Pull request, then manual run | Same Terraform flow, running side by side with Azure DevOps. Apply only runs by hand, so the two never write to the same state at once |
| **Databricks (Azure DevOps)** | Changes to `src/`, `tests/` or the bundle | Runs `pytest` on a local Spark, then `bundle validate`. After merge, deploys the bundle and runs the job |
| **Databricks job** | Each deploy | `clean_bills` writes the silver table, then `check_silver` fails the job if there are duplicates, empty values or no rows |

### Infra pipeline in Azure DevOps
![Infra pipeline](docs/images/01-infra-pipeline.png)

### Databricks pipeline in Azure DevOps
![Databricks pipeline](docs/images/02-databricks-pipeline.png)

### Same Terraform from GitHub Actions
![GitHub Actions](docs/images/03-github-actions.png)

---

## The data job

The raw file in **bronze** has duplicates, a missing amount, a missing customer and a date in the wrong format. The job:

1. Removes duplicate rows
2. Drops rows with no customer or no amount
3. Turns `amount` into a number
4. Reads both date formats safely, so one bad date doesn't crash the job

Six messy rows become **three clean rows** in `dbw_dataops_dev.silver.bills_clean`.

![Job run](docs/images/04-databricks-job-run.png)

![Silver table](docs/images/05-silver-table.png)

---

## Security

| What | How |
|---|---|
| Pipeline login to Azure | **Workload identity federation (OIDC)** in both Azure DevOps and GitHub. No client secret is stored anywhere |
| Terraform state | Remote backend in Blob Storage, using Azure AD auth, with a separate state file for each environment |
| Storage access for Databricks | The **access connector's managed identity** has Storage Blob Data Contributor. No storage keys |
| Data permissions | Unity Catalog: catalog, schemas, storage credential, external location, and GRANTs per identity |
| Secrets | Stored in **Key Vault** and read in Databricks through a Key Vault-backed **secret scope**. Printed values show as `[REDACTED]` |
| Least privilege | Databricks gets **Key Vault Secrets User** (read only). Writing secrets needs **Secrets Officer** |

![Secret read through the scope](docs/images/06-key-vault-secret.png)

---

## Cost control

| What | How |
|---|---|
| Cluster policy | Clusters auto-terminate after at most 30 minutes, with 2 workers max, and get an `owner` tag |
| Budget as code | $15 a month on the dev resource group, with an alert at **80% actual** and at **100% forecast** |
| Tags | Every Terraform resource gets `owner`, `env` and `managed_by` from one shared `locals` block |
| Tag check script | `scripts/find_untagged.py` found **24 of 24** resources untagged. After adding tags in Terraform it went down to **7**, which are managed by Databricks or were created outside the code |
| Dev only | A `deploy_data` switch keeps the expensive data side out of prod |

The budget alert fired the same day it was created:

![Budget alert](docs/images/07-budget-alert.png)

---

## Problems I hit and fixed

| Problem | Cause | Fix |
|---|---|---|
| `403` reading Terraform state, even as Owner | Owner is a **management** role, not a **data** role | Added Storage Blob Data Contributor |
| Plan wanted to destroy and recreate a subnet after the refactor into modules | The old resource label didn't match my `moved` block | Corrected the `from` address, and the plan showed 0 changes |
| `terraform: command not found` on the hosted agent | Each job gets a fresh machine | Installed Terraform in every job |
| Databricks job failed while parsing dates | Strict date parsing failed on the wrong format | Switched to a safe parse that returns empty instead of crashing |
| `bundle validate` returned `403` | The workspace's ingress network policy only allowed the UI | Allowed access (lab only). In production I'd allow specific IPs or use a self-hosted agent |
| Unit test errored before running (`Py4JJavaError`) | Spark couldn't start on the agent | Pinned Java 17 and bound Spark to localhost |
| `JAVA_HOME` came through empty | I used `$( )`, which is Azure DevOps syntax, where bash needs `${ }` | Changed it to `${JAVA_HOME_17_X64}` |
| `Cannot resolve function try_to_date` in the test | The function exists only on Databricks, not in open-source Spark | Used `to_date(try_to_timestamp(...))`, which works on both |
| GitHub login failed with `AADSTS700213` | GitHub's subject now includes the owner and repo **IDs** | Updated the federated credentials to match the presented subject exactly |
| `terraform fmt -check` failed | New lines weren't aligned | Ran `terraform fmt -recursive` |

---

## Notes

- This is a lab built on a personal subscription. A few shortcuts are **lab only**, such as the open ingress network policy and a broad admin role for the test user.
- The Databricks resources were torn down **through code** after the screenshots were taken, by setting `deploy_data = false`. Terraform can rebuild everything in one pipeline run.
