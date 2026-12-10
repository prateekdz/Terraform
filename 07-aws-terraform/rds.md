# RDS

Amazon RDS is a managed relational database service. Terraform can create DB instances, parameter groups, subnet groups, security groups, backups, and monitoring resources. Databases are usually long-running billable systems and require explicit backup and deletion procedures.

```hcl
resource "aws_db_subnet_group" "main" {
  name       = "learning-db-subnets"
  subnet_ids = [aws_subnet.private["private-a"].id, aws_subnet.private["private-b"].id]
}

resource "aws_db_instance" "learning" {
  identifier             = "learning-postgres"
  engine                 = "postgres"
  engine_version         = "16"
  instance_class         = "db.t3.micro"
  allocated_storage      = 20
  storage_type           = "gp3"
  storage_encrypted      = true
  db_name                = "app"
  username               = "db_admin"
  manage_master_user_password = true
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false
  multi_az               = false

  backup_retention_period = 7
  deletion_protection     = true
  skip_final_snapshot     = false
  final_snapshot_identifier = "learning-postgres-final"

  apply_immediately = false
}
```

`manage_master_user_password = true` makes RDS manage the master credential in AWS Secrets Manager for supported engines. Do not put a password in Terraform variables or `.tfvars`. Multi-AZ, engine, storage, I/O, backups, monitoring, snapshots, and cross-region transfer add charges.

## Network and IAM

The database must use private subnets and a security group referencing only approved application groups or clients. IAM database authentication can complement, not replace, network controls. Some applications and engines need longer-lived database authorization, and password rotation must be coordinated with the application.

Use parameter groups for reviewed engine settings and set maintenance/backups to fit recovery objectives. Automate patching carefully; parameter changes can require restarts and some changes can be disruptive.

## Encryption and recovery

Encrypt storage with AWS KMS and define key rotation and deletion policies. Encryption protects data at rest; TLS protects client traffic in transit. Configure certificate validation and secrets retrieval in applications. Encrypted snapshots and logs need corresponding backup and KMS permissions.

## Cost and cleanup

RDS instances, Multi-AZ replicas, provisioned IOPS, storage, backup above entitlement, snapshots, enhanced monitoring, and cross-region operations can produce significant charges. Before destroy:

- Back up or export the database.
- Turn off deletion protection deliberately in a reviewed change.
- Set `skip_final_snapshot = false` and verify the snapshot identifier.
- Review snapshots and automated backups retained after deletion.
- Remove the DB subnet group and security group after the instance is gone.

**References:** [RDS](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Welcome.html), [DB instance resource](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance), [Secrets Manager integration](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/rds-secrets-manager.html), [Encryption](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Overview.Encryption.html).
