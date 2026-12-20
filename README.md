# Terraform Remote State, State Locking and VPC Peering

Terraform state is stored in a shared S3 bucket and locked with DynamoDB, so two engineers cannot apply at the same time. That remote backend is then used to build two VPCs, connect them with VPC peering, and prove that their instances reach each other over private IPs.

**Region:** `ap-southeast-1` (Singapore)

## Contents
- [Architecture](#architecture)
- [Results](#results)
- [Project structure](#project-structure)
- [How it works](#how-it-works)
- [How to run](#how-to-run)
- [Evidence](#evidence)
- [Notes for the reviewer](#notes-for-the-reviewer)
- [Clean up](#clean-up)

## Architecture

![Backend stack with S3 and DynamoDB, and main stack with two peered VPCs](docs/architecture.png)

> The diagram shows the lab default, `t3.micro`. This deployment uses `t2.micro`; see [Notes for the reviewer](#notes-for-the-reviewer).

| | VPC-A | VPC-B |
|---|---|---|
| VPC CIDR | `10.0.0.0/16` | `10.1.0.0/16` |
| Subnet | `10.0.1.0/24` | `10.1.1.0/24` |
| Peering route | `10.1.0.0/16` to peering | `10.0.0.0/16` to peering |
| SSH (22) allowed from | `my_ip/32` | `my_ip/32` |
| ICMP allowed from | `10.1.0.0/16` | `10.0.0.0/16` |

## Results

| Test | Result | Evidence |
|---|---|---|
| State stored in S3, versioning enabled | Passed | [05](evidence/05-s3-state-object.txt) |
| Peering status | `active` | [06](evidence/06-peering-active.txt) |
| Second terminal blocked by the lock | `Error acquiring the state lock` | [09](evidence/09-lock-error.txt) |
| Stale lock released with `force-unlock` | Passed | [12](evidence/12-force-unlock.txt) |
| Ping EC2-A to EC2-B, and EC2-B to EC2-A | 0% packet loss | [13](evidence/13-ping-both-ways.txt) |
| Ping after removing the A-to-B route | 100% packet loss | [14](evidence/14-route-removed-ping-fails.txt) |
| Ping after restoring the route | 0% packet loss | [15](evidence/15-route-restored-ping-works.txt) |

## Project structure

```text
.
├── backend/            # S3 bucket and DynamoDB table (local state)
├── main/               # Main stack (S3 remote state)
│   ├── backend.tf      # Remote backend settings
│   ├── main.tf         # Calls the VPC module twice
│   ├── peering.tf      # Peering connection and both routes
│   ├── security.tf     # SG-A and SG-B
│   ├── compute.tf      # AMI lookup, key pair, EC2-A and EC2-B
│   ├── variables.tf    # Inputs and validation rules
│   ├── outputs.tf      # Public and private IPs, peering status
│   └── modules/vpc/    # Reusable VPC module
├── docs/               # Architecture diagram
└── evidence/           # Command output for each requirement
```

## How it works

1. **Backend:** `backend/` creates the S3 bucket (versioning, AES256, all public access blocked) and the DynamoDB table (`LockID`, on-demand billing). It uses local state because the bucket must exist before anything can store state in it.
2. **Remote state:** `main/` stores its state at `iac/vpc-peering/terraform.tfstate`. While a command holds the lock, DynamoDB contains an item with the lock ID, and other commands are refused.
3. **VPCs:** one module is called twice. Each VPC gets a subnet, an internet gateway and a route table with a default route.
4. **Peering:** the connection is auto-accepted because both VPCs are in the same account and region. Each route table needs its own route: one carries the requests, the other the replies.
5. **Instances:** the Amazon Linux 2023 AMI comes from the SSM public parameter, so no AMI ID is hardcoded.
6. **Tags:** every taggable resource has `Project`, `Env` and `ManagedBy = terraform`.

## How to run

**Requirements:** Terraform 1.5 or newer, AWS CLI with credentials configured, and an SSH key at `~/.ssh/id_ed25519` (change it with `public_key_path`).

**1. Create the backend**

```bash
cd backend
terraform init
terraform apply
```

**2. Connect the main stack**

Copy the `bucket_name` and `lock_table_name` outputs into `main/backend.tf`. Backend blocks cannot use variables.

**3. Set your IP**

```bash
cd ../main
cp terraform.tfvars.example terraform.tfvars
curl -4 https://checkip.amazonaws.com   # put this value in terraform.tfvars
```

**4. Create the main stack**

```bash
terraform init
terraform apply
```

**5. Test the connection** (swap `a` and `b` for the other direction)

```bash
ssh -i ~/.ssh/id_ed25519 ec2-user@$(terraform output -raw ec2_a_public_ip) \
  "ping -c 4 $(terraform output -raw ec2_b_private_ip)"
```

**6. Prove the peering route matters**

```bash
terraform apply -var enable_route_a_to_b=false   # ping from EC2-A now fails
terraform apply                                  # route restored, ping works
```

## Evidence

| Requirement | Files |
|---|---|
| **Part 1:** Backend bucket and lock table | [01 bucket settings](evidence/01-s3-bucket-settings.txt), [02 describe-table](evidence/02-dynamodb-describe-table.txt) |
| **Part 2:** Remote backend and state object | [03 init](evidence/03-main-init.txt), [05 state object](evidence/05-s3-state-object.txt) |
| **Part 3:** Two VPCs | [04 apply](evidence/04-main-apply.txt), [07 route tables](evidence/07-route-tables.txt) |
| **Part 4:** Peering and routes | [06 peering](evidence/06-peering-active.txt), [07 route tables](evidence/07-route-tables.txt) |
| **Part 5:** Instances | [08 instance types](evidence/08-instances.txt) |
| **Part 6:** State locking | [09 lock error](evidence/09-lock-error.txt), [10 lock item](evidence/10-lock-scan.txt), [11 cancelled apply](evidence/11-terminal1-apply-cancelled.txt), [12 force-unlock](evidence/12-force-unlock.txt) |
| **Part 7:** Connectivity | [13 ping both ways](evidence/13-ping-both-ways.txt), [14 route removed](evidence/14-route-removed-ping-fails.txt), [15 route restored](evidence/15-route-restored-ping-works.txt) |
| **Constraints:** `fmt`, `validate`, instance type check | [16 checks](evidence/16-fmt-validate.txt) |

## Notes for the reviewer

- **Instance type:** `t2.micro` is used because it is the only type this AWS account lists as free-tier eligible. The validation rule rejects every other type.
- **Stuck lock:** Ctrl+C twice (sent as SIGINT) released the lock cleanly. To get a stale lock, a second apply was killed with SIGKILL. The process was confirmed dead before `force-unlock` was run.
- **Route test:** the route changes were applied from saved plans, using the `enable_route_a_to_b` variable.
- **Deprecation warning:** `dynamodb_table` is deprecated in the Terraform version used (1.17.2), but the assignment requires it.
- **Masked values:** the AWS account ID and hostname are replaced with placeholders in `evidence/`.

## Clean up

1. Run `terraform destroy` in `main/`.
2. Empty the state bucket, including all object versions.
3. Run `terraform destroy` in `backend/`.
