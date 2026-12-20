# Terraform Remote State, State Locking and VPC Peering

Terraform state is stored in S3 and locked with DynamoDB. The main stack builds two VPCs in `ap-southeast-1` and connects them with VPC peering.

![Architecture](docs/architecture.png)

## Structure

- `backend/`: S3 bucket and DynamoDB lock table
- `main/`: VPCs, peering, security groups and EC2 instances
- `main/modules/vpc/`: reusable VPC module
- `evidence/`: output of every test

## Run

```bash
# 1. Create the backend
cd backend
terraform init && terraform apply

# 2. Put the two output names in main/backend.tf, then set my_ip
cd ../main
cp terraform.tfvars.example terraform.tfvars

# 3. Create the main stack
terraform init && terraform apply
```

## Results

| Test | Result | Evidence |
|---|---|---|
| State in S3 with versioning | Passed | [05](evidence/05-s3-state-object.txt) |
| DynamoDB table with `LockID` | Passed | [02](evidence/02-dynamodb-describe-table.txt) |
| State locking | Second terminal blocked | [09](evidence/09-lock-error.txt), [10](evidence/10-lock-scan.txt) |
| Force-unlock of a stale lock | Passed | [12](evidence/12-force-unlock.txt) |
| VPC peering and routes | Active | [06](evidence/06-peering-active.txt), [07](evidence/07-route-tables.txt) |
| Ping in both directions | 0% packet loss | [13](evidence/13-ping-both-ways.txt) |
| Ping with the route removed | 100% packet loss | [14](evidence/14-route-removed-ping-fails.txt) |
| Ping with the route restored | 0% packet loss | [15](evidence/15-route-restored-ping-works.txt) |

## Notes

- The instances use `t2.micro`, not the `t3.micro` in the diagram, because it is the only free-tier type in this AWS account.
- Ctrl+C released the lock cleanly, so the stale lock was created by killing the process.
- The AWS account ID and hostname are masked in the evidence.
