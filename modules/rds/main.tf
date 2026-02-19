# ------------------------------------------------------------------------------
# Random Password
# ------------------------------------------------------------------------------

resource "random_password" "master" {
  length  = 32
  special = false

  lifecycle {
    ignore_changes = [result]
  }
}

# ------------------------------------------------------------------------------
# DB Subnet Group
# ------------------------------------------------------------------------------

resource "aws_db_subnet_group" "this" {
  name       = "${var.identifier}-subnet-group"
  subnet_ids = var.subnet_ids

  tags = merge(var.tags, {
    Name = "${var.identifier}-subnet-group"
  })
}

# ------------------------------------------------------------------------------
# Parameter Group
# ------------------------------------------------------------------------------

resource "aws_db_parameter_group" "this" {
  name   = "${var.identifier}-params"
  family = "postgres16"

  parameter {
    name  = "log_connections"
    value = "1"
  }

  parameter {
    name  = "log_disconnections"
    value = "1"
  }

  parameter {
    name         = "log_min_duration_statement"
    value        = "1000"
    apply_method = "pending-reboot"
  }

  tags = merge(var.tags, {
    Name = "${var.identifier}-params"
  })
}

# ------------------------------------------------------------------------------
# RDS Instance
# ------------------------------------------------------------------------------

resource "aws_db_instance" "this" {
  identifier = var.identifier

  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.allocated_storage * 2
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.db_name
  username = var.master_username
  password = random_password.master.result

  multi_az               = var.multi_az
  db_subnet_group_name   = aws_db_subnet_group.this.name
  parameter_group_name   = aws_db_parameter_group.this.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  backup_retention_period = var.backup_retention_days
  backup_window           = "03:00-04:00"
  maintenance_window      = "Mon:04:00-Mon:05:00"

  skip_final_snapshot       = true
  final_snapshot_identifier = "${var.identifier}-final"
  deletion_protection       = false
  copy_tags_to_snapshot     = true

  tags = merge(var.tags, {
    Name = var.identifier
  })
}

# ------------------------------------------------------------------------------
# Check block — verify engine version
# ------------------------------------------------------------------------------

check "engine_version_supported" {
  assert {
    condition     = contains(["14.10", "15.5", "16.1", "16.2", "16.3"], var.engine_version)
    error_message = "Engine version ${var.engine_version} may not be supported. Verify in AWS console."
  }
}
