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