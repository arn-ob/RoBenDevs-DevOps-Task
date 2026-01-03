# DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "${local.name_prefix}-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "${local.name_prefix}-db-subnet-group"
  }
}

# RDS Security Group
resource "aws_security_group" "rds" {
  name        = "${local.name_prefix}-rds-sg"
  description = "Security group for Aurora PostgreSQL"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
    description = "PostgreSQL from allowed CIDR blocks"
  }

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_node_group.id]
    description     = "PostgreSQL from EKS nodes"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-rds-sg"
  }
}

# Random password for RDS
resource "random_password" "rds_password" {
  length  = 16
  special = true
}

# Store password in AWS Secrets Manager (optional but recommended)
resource "aws_secretsmanager_secret" "rds_password" {
  name = "${local.name_prefix}-rds-password"

  tags = {
    Name = "${local.name_prefix}-rds-password"
  }
}

resource "aws_secretsmanager_secret_version" "rds_password" {
  secret_id     = aws_secretsmanager_secret.rds_password.id
  secret_string = random_password.rds_password.result
}

# Aurora PostgreSQL Cluster
resource "aws_rds_cluster" "main" {
  cluster_identifier = "${local.name_prefix}-aurora-postgres"
  engine             = "aurora-postgresql"
  engine_version     = var.rds_engine_version
  database_name      = var.rds_db_name
  master_username    = var.rds_username
  master_password    = random_password.rds_password.result

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.main.name

  backup_retention_period      = 7
  preferred_backup_window      = "03:00-04:00"
  preferred_maintenance_window = "mon:04:00-mon:05:00"

  enabled_cloudwatch_logs_exports = ["postgresql"]

  skip_final_snapshot   = true
  deletion_protection   = false
  storage_encrypted     = true
  copy_tags_to_snapshot = true

  tags = {
    Name = "${local.name_prefix}-aurora-postgres-cluster"
  }
}

# Aurora PostgreSQL Cluster Parameter Group
resource "aws_rds_cluster_parameter_group" "main" {
  name        = "${local.name_prefix}-aurora-postgres-params"
  family      = "aurora-postgresql17"
  description = "Parameter group for Aurora PostgreSQL 17.4"

  tags = {
    Name = "${local.name_prefix}-aurora-postgres-params"
  }
}

# Aurora PostgreSQL Cluster Instance
resource "aws_rds_cluster_instance" "main" {
  identifier         = "${local.name_prefix}-aurora-postgres-instance"
  cluster_identifier = aws_rds_cluster.main.id
  instance_class     = var.rds_instance_class
  engine             = aws_rds_cluster.main.engine
  engine_version     = aws_rds_cluster.main.engine_version

  publicly_accessible = true

  performance_insights_enabled          = true
  performance_insights_retention_period = 7
  monitoring_interval                   = 60

  tags = {
    Name = "${local.name_prefix}-aurora-postgres-instance"
  }
}

