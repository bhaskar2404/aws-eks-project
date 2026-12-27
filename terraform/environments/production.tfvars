environment         = "production"
vpc_cidr            = "10.2.0.0/16"
availability_zones  = ["us-east-1a", "us-east-1b", "us-east-1c"]
single_nat_gateway  = false
node_instance_type  = "m6i.large"
node_min            = 3
node_max            = 9
db_instance_class   = "db.r6g.large"
kafka_instance_type = "kafka.m5.large"

# Required: replace with your own IAM role ARN (see the Phase 3 guide).
admin_principal_arns = []
