# GCP Static Website — Terraform IaC

A complete Infrastructure as Code project that provisions and serves a static website on Google Cloud Platform using Terraform. Built following the [freeCodeCamp Terraform IaC 52-minute course](https://www.youtube.com/c/freecodecamp).

## Architecture

```
Browser → Global Forwarding Rule (port 80)
        → HTTP Target Proxy
        → URL Map
        → Backend Bucket (Cloud CDN)
        → Cloud Storage Bucket (index.html)
```

DNS is managed via Cloud DNS, with a static global IP mapped to `website.<your-domain>`.

## Resources provisioned

| Resource | Description |
|---|---|
| `google_storage_bucket` | Stores the static website files |
| `google_storage_bucket_object` | Uploads `index.html` to the bucket |
| `google_storage_bucket_iam_member` | Grants public read access (`allUsers`) |
| `google_compute_global_address` | Reserves a static external IP |
| `google_dns_record_set` | Creates an A record pointing to the static IP |
| `google_compute_backend_bucket` | Exposes the bucket as a CDN-enabled backend |
| `google_compute_url_map` | Routes incoming traffic to the backend bucket |
| `google_compute_target_http_proxy` | HTTP proxy wired to the URL map |
| `google_compute_global_forwarding_rule` | Forwards port 80 traffic to the proxy |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0
- [Google Cloud SDK](https://cloud.google.com/sdk/docs/install) installed and authenticated
- A GCP project with billing enabled
- A Cloud DNS managed zone already created in your project
- GCP org policy `constraints/storage.publicAccessPrevention` set to **not enforced** for your project

## Project structure

```
.
├── infra/
│   ├── main.tf           # All GCP resources
│   ├── provider.tf       # Google provider configuration
│   ├── variables.tf      # Input variable declarations
│   └── terraform.tfvars  # Your variable values (git-ignored)
└── website/
    └── index.html        # Static site content
```

## Setup

**1. Clone the repo**

```bash
git clone <your-repo-url>
cd fcc-yt-terraform-iac-52min-course/infra
```

**2. Create your `terraform.tfvars`**

```hcl
gcp_project_id = "your-gcp-project-id"
gcp_region     = "us-east1"
```

**3. Authenticate with GCP**

```bash
gcloud auth application-default login
```

**4. Initialise Terraform**

```bash
terraform init
```

**5. Preview the changes**

```bash
terraform plan
```

**6. Apply**

```bash
terraform apply
```

## Teardown

To destroy all provisioned resources:

```bash
terraform destroy
```

## Notes

- `terraform.tfvars` is git-ignored — never commit your project ID or credentials
- The DNS zone must exist in GCP before applying — Terraform reads it as a data source, it does not create it
- Cloud CDN caches content at Google's edge nodes; allow a few minutes after `apply` for the site to be reachable
