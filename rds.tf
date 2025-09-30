module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.6.0"

  identifier = "replica-postgresql-master"

  # Postgres settings (Task requires Postgres on 5432)
  engine               = "postgres"
  engine_version       = "15"         # pick a supported version; 15 is good
  family               = "postgres15" # parameter group family
  major_engine_version = "15"
  port                 = 5432 # number, not string

  instance_class        = "db.t3.micro"
  allocated_storage     = 20
  max_allocated_storage = 100
  multi_az              = false
  publicly_accessible   = false
  deletion_protection   = true
  skip_final_snapshot   = true
  backup_retention_period = 7  # task 4
  apply_immediately       = true

  db_name                             = "replicaPostgresql"
  username                            = "replica_postgresql"
  password                            = "UberSecretPassword"
  manage_master_user_password         = false
  iam_database_authentication_enabled = true


  create_db_subnet_group = false
  db_subnet_group_name   = module.vpc.database_subnet_group_name


  vpc_security_group_ids = [module.db_security_group.security_group_id]


  monitoring_interval    = 30
  monitoring_role_name   = "MyRDSMonitoringRole"
  create_monitoring_role = true

  maintenance_window = "Mon:00:00-Mon:03:00"
  backup_window      = "03:00-06:00"

  tags = {
    Owner       = "user"
    Environment = "dev"






  }


  # parameters = [
  #   { name = "log_min_duration_statement", value = "500" }
  # ]
}


module "db_replica" {
  source  = "terraform-aws-modules/rds/aws"
  version = "6.6.0"

  identifier          = "replica-postgresql-replica"
  replicate_source_db =  module.db.db_instance_arn #  points at PRIMARY

  engine               = "postgres"
  engine_version       = "15"
  family               = "postgres15"
  major_engine_version = "15"
  port                 = 5432
  instance_class       = "db.t3.micro"

  # Networking
  create_db_subnet_group = false
  db_subnet_group_name   = module.db.db_subnet_group_id
  vpc_security_group_ids = [module.db_security_group.security_group_id]


  create_db_parameter_group = false
  create_db_option_group    = false

  publicly_accessible = false
  deletion_protection = false
  skip_final_snapshot = true
  backup_retention_period = 0
}

output "rds_replica_address" {
  value = module.db_replica.db_instance_address
}

output "rds_endpoint" {
  value = module.db.db_instance_endpoint
}