# AWS Terraform Demo

Terraform configuration for an AWS application environment.

## Architecture

![AWS architecture](docs/aws-architecture.png)

[Editable draw.io diagram](docs/aws-architecture.drawio)

## Resources

- VPC with public and private subnets across two availability zones
- Private EKS cluster and managed worker nodes
- SNS topic, SQS queue and dead-letter queue
- Encrypted Multi-AZ PostgreSQL RDS instance
- Secrets Manager database credentials with 90-day automatic rotation
- Daily RDS backups copied from Mumbai to Singapore

## Project structure

The root configuration connects the modules in `modules/`:

- `network` - VPC, subnets and routing
- `eks` - cluster and worker nodes
- `messaging` - SNS and SQS
- `database` - RDS, credentials and rotation
- `backup` - backup plan and recovery vault

## Deployment

Use existing AWS credentials, an S3 state bucket and a DynamoDB locking table.
If you don't already have a `terraform.tfvars` file, copy
`sample.tfvars` to `terraform.tfvars` and set the deployment values.
The primary and recovery regions must differ. Secrets Manager generates the
database credentials; remove any old `db_password` entry from `terraform.tfvars`.

Initialize Terraform, review the plan, and apply it:

```sh
terraform init \
  -backend-config="bucket=YOUR-STATE-BUCKET" \
  -backend-config="key=thanu-demo/primary.tfstate" \
  -backend-config="region=ap-southeast-1" \
  -backend-config="dynamodb_table=YOUR-LOCK-TABLE" \
  -backend-config="encrypt=true"
terraform fmt -check
terraform validate
terraform plan -out=deployment.tfplan
terraform apply deployment.tfplan
terraform output
```

Terraform state and saved plans contain the database password. Restrict access
to both. Review AWS costs before applying; EKS, NAT gateways, RDS, Secrets
Manager, Lambda and backups incur charges. Enable account-level EBS encryption
for worker node volumes.

The database secret ARN is available in the `database_secret_arn` output.
Rotation uses a Lambda function in the VPC and may start immediately when
enabled. Monitor rotation failures; do not change the secret-generation
settings to rotate the password. The secret is retained if its CloudFormation
stack is deleted; remove it separately when it is no longer needed.

The EKS API endpoint is private. Access requires network connectivity to the
VPC; this project does not create a VPN or access host. RDS deletion protection
is enabled, and deletion requires a final snapshot.

## Disaster recovery

RDS backups run daily at 20:00 UTC. Local backups are retained for 14 days and
copies in the recovery region for 30 days. Failover is manual, and recovery
depends on the latest successful copy. Monitor backup jobs and test restores.

To recover in the secondary region:

1. Use separate Terraform state that is accessible during a primary-region
   outage. Set `deployment_mode = "recovery"` and `primary_region` to the
   recovery region.
2. Review and apply the recovery plan. It creates the network, EKS, messaging,
   database subnet group and security group, but no database or backup plan.
3. Restore the copied RDS recovery point through AWS Backup using the new
   database subnet group and security group. The restore role needs access to
   the recovery KMS key. Reset the restored database password and establish a
   recovery-region secret and rotation before connecting the application.
4. Deploy the application and update its database, SNS, SQS and traffic
   endpoints. The restored database is not managed by the recovery state.

SQS messages, application images, secrets and DNS are not replicated. The
project does not configure automatic failover or backup-failure alarms.
