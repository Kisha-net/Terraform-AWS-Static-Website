# Terraform AWS Static Website

A simple Terraform project that provisions an AWS EC2 instance and automatically deploys a static website using Apache.

## Features

- Provisions an Ubuntu EC2 t3.micro instance on AWS
- Dynamically retrieves the latest Ubuntu AMI
- Creates an SSH key pair
- Creates a Security Group allowing HTTP and SSH traffic
- Connects via SSH and runs `web.sh` to install Apache and deploy a static site from a downloadable template
- Stores Terraform state remotely in an Amazon S3 bucket
- Fully reproducible infrastructure using Terraform

---

# Architecture

```
                    +-----------------------+
                    |     Terraform CLI     |
                    +-----------+-----------+
                                |
                                |
                        terraform apply
                                |
        -------------------------------------------------
        |                     AWS                        |
        |                                               |
        |   +----------------------------+              |
        |   |      S3 Backend Bucket     |              |
        |   | (Stores Terraform State)   |              |
        |   +----------------------------+              |
        |                                               |
        |   +----------------------------+              |
        |   |      Security Group        |              |
        |   |  SSH (22) + HTTP (80)      |              |
        |   +-------------+--------------+              |
        |                 |                             |
        |                 |                             |
        |          +------+-------+                     |
        |          | Ubuntu EC2   |                     |
        |          | Apache Web   |                     |
        |          | Static Site  |                     |
        |          +--------------+                     |
        -------------------------------------------------
```

---

## Project Structure

```

├── backend.tf        # Remote Terraform backend
├── provider.tf       # AWS provider + region
├── vars.tf           # Variables (region, zone, AMI IDs)
├── get_ami_id.tf     # Dynamic AMI lookup
├── instance.tf       # EC2 instance configuration + remote provisioner
├── securityGrp.tf    # Security group rules
├── keyPair.tf        # SSH key pair
├── web.sh            # Bootstrap script (Apache + static site)
├── .gitignore
├── README.md
├── images/
│   ├── instance.png
│   ├── sg.png
│   ├── s3bucket.png
│   └── webapp.png
└── dovekey           # Generated locally (ignored by Git; not committed)
```

## Usage

### Prerequisites
- AWS CLI configured (`aws configure`)
- Terraform installed
- An existing S3 bucket for remote state
- SSH key pair generated:
  ```bash
  ssh-keygen -t rsa -b 4096 -f dovekey -N ""
  ```

### Deploy

```bash
terraform init   # Initialize Terraform
terraform plan   # Preview the execution plan
terraform apply  # Deploy the infrastructure
```

Once applied, grab the public IP from the output and open it in your browser.

### Destroy

```bash
terraform destroy
```

### Re-deploying from scratch (e.g. after manually deleting resources)

```bash
rm -rf .terraform/ .terraform.lock.hcl terraform.tfstate terraform.tfstate.backup
terraform init
terraform apply
```

## Security Notes

- `dovekey` (private key) is in `.gitignore` — never commit it
- `terraform.tfstate` is in `.gitignore` — it contains sensitive resource info
- SSH is currently open to `0.0.0.0/0` — restrict to your IP in `securityGrp.tf` for better security