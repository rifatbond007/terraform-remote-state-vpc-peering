# Terraform remote state, state locking and VPC peering

Region: `ap-southeast-1`. State is stored in S3 and locked with DynamoDB. The main
stack builds two VPCs, peers them, and runs one Amazon Linux 2023 instance in each.

## Layout
- `backend/`: state bucket and lock table (local state)
- `main/`: VPCs, peering, security groups, instances (S3 backend)
- `main/modules/vpc/`: reusable VPC module, called twice
- `evidence/`: command output for each checklist item

## Run
1. `cd backend && terraform init && terraform apply`
2. Put the two outputs in `main/backend.tf` (backend blocks cannot use variables).
3. `cd ../main`, copy `terraform.tfvars.example` to `terraform.tfvars`, set `my_ip`.
4. `terraform init && terraform apply`

## Evidence
| File | Shows |
|---|---|
| 01, 05 | Bucket versioning, encryption, public access block, state object |
| 02 | Lock table with the `LockID` key |
| 03, 04 | S3 backend init and main apply |
| 06, 07, 08 | Active peering, route tables, instance types |
| 09, 10, 11 | Lock error, lock item in DynamoDB, cancelled apply |
| 12 | Stale lock and `force-unlock` |
| 13 | Ping A to B and B to A, 0% loss |
| 14, 15 | Ping fails without the route, works once restored |
| 16 | `fmt`, `validate`, rejected instance type, clean plan |

## Notes
- **Masked values:** the AWS account ID, hostname and home IP are replaced with placeholders in `evidence/`.
- **Instance type:** `t2.micro`, the only type this account lists as free-tier eligible.
- **Stuck lock:** Ctrl+C twice (sent as SIGINT) released the lock cleanly, so a crash was
  simulated with SIGKILL. The process was confirmed dead before `force-unlock`.
- **Route test:** `enable_route_a_to_b=false` removes the VPC-A peering route. Changes were
  applied from saved plans.
- **SSH source:** the ISP uses several public IPs, so `my_ip` is the one the instances see.
- **`dynamodb_table`** is deprecated in this Terraform version but required by the lab.

## Clean up
Destroy `main/` first. Then empty the versioned bucket and destroy `backend/`.
