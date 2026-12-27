# Orders application (Phase 5)

Needs JDK 21, Maven, Docker, Terraform 1.11+. Run from `aws_eks_app`.

```bash
docker compose -f local/compose.yaml up -d

# create the SNS topic and SQS queue in Floci
terraform -chdir=../aws_eks_infra/terraform/local init
terraform -chdir=../aws_eks_infra/terraform/local apply

export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test
mvn clean verify
mvn spring-boot:run -Dspring-boot.run.profiles=local
```

In a second terminal:

```bash
curl -i -X POST http://localhost:8080/api/v1/orders -H 'Content-Type: application/json' \
  -d '{"customerId":"c1","product":"book","quantity":1,"amount":12.50}'
curl http://localhost:8080/api/v1/orders/PASTE_ID
curl -i -X PUT http://localhost:8080/api/v1/orders/PASTE_ID -H 'Content-Type: application/json' \
  -d '{"version":0,"product":"book","quantity":2,"amount":25.00}'
curl http://localhost:8080/actuator/health
```

Check the notification:

```bash
AWS_DEFAULT_REGION=us-east-1 aws sqs receive-message --endpoint-url http://localhost:4566 \
  --queue-url http://localhost:4566/000000000000/orders-local-notifications --wait-time-seconds 5
```

Stop: `docker compose -f local/compose.yaml down`. Floci keeps nothing here, so after a restart delete
`terraform.tfstate*` in the local Terraform folder and apply again.

## Still to do
Integration tests, circuit breaker, tracing, Dockerfile, Helm chart and the application Jenkinsfile.
