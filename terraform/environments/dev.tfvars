environment         = "dev"
vpc_cidr            = "10.0.0.0/16"
availability_zones  = ["us-east-1a", "us-east-1b", "us-east-1c"]
single_nat_gateway  = true
node_instance_type  = "t3.large"
node_min            = 2
node_max            = 4
db_instance_class   = "db.t4g.medium"
kafka_instance_type = "kafka.t3.small"

# Required: replace with your own IAM role ARN (see the Phase 3 guide).
admin_principal_arns = []
