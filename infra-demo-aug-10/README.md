# infra-demo-aug-10 AWS three-tier infrastructure

Terraform for a generic, secure AWS deployment shaped for [`iamtejasmane/aws-three-tier-web-app`](https://github.com/iamtejasmane/aws-three-tier-web-app). The stack follows the workshop-style three-tier pattern: public entry point, isolated web tier, isolated app tier, and private database tier.

## Architecture

- Multi-AZ VPC with public, web, application, and database subnets.
- Public Application Load Balancer accepts HTTP traffic and forwards only to private web instances.
- Internal Application Load Balancer accepts traffic only from the web tier and forwards to private app instances.
- Auto Scaling Groups for web and app tiers using Amazon Linux 2023 launch templates with IMDSv2 required.
- RDS MySQL in private database subnets with encryption, Multi-AZ, backups, random generated password, and deletion protection enabled by default.
- Private, encrypted, versioned S3 artifact bucket for application bundles.
- AWS Systems Manager instance profile for administration without opening SSH.

## Auto Scaling architecture

The web and application tiers each use an Auto Scaling Group with a CPU target
tracking policy. AWS watches `ASGAverageCPUUtilization` for each group and
adds instances when average CPU is above the configured target. It removes
instances when demand falls, while retaining the configured minimum capacity.
The groups start with two instances by default and can grow to four.

### Scaling configuration

| Variable | Default | Purpose |
| --- | ---: | --- |
| `web_min_capacity` | 2 | Minimum web tier instances |
| `web_desired_capacity` | 2 | Initial web tier instances |
| `web_max_capacity` | 4 | Maximum web tier instances |
| `web_target_cpu_utilization` | 55 | Web target average CPU percentage |
| `app_min_capacity` | 2 | Minimum application tier instances |
| `app_desired_capacity` | 2 | Initial application tier instances |
| `app_max_capacity` | 4 | Maximum application tier instances |
| `app_target_cpu_utilization` | 60 | Application target average CPU percentage |

Minimum capacities must be at least one, maximum capacities cannot be below
their matching minimum, and desired capacity must be within that range. CPU
targets must be greater than zero and no greater than 100. For example, raise
the web tier ceiling and lower its CPU target in `terraform.tfvars`:

```hcl
web_max_capacity           = 6
web_target_cpu_utilization = 45
```

### Rolling instance refresh

Launch template updates trigger a rolling instance refresh for each tier. The
refresh keeps at least 90% of instances healthy, permits up to 110% capacity
for a controlled surge, waits 300 seconds for instance warm-up, and skips
instances that already match the current launch template. The Auto Scaling
Groups also use a 300-second ELB health-check grace period. These settings
preserve the existing target group health checks while reducing deployment
disruption.

## Security defaults

- No public IPs on web, app, or database instances.
- No SSH ingress security-group rule; use Session Manager if access is needed.
- Database accepts MySQL only from the app tier security group.
- App tier accepts port `4000` only from the internal ALB.
- Web tier accepts port `80` only from the public ALB.
- Artifact bucket blocks all public access and enables server-side encryption.

## Deploy

```bash
cd infra-demo-aug-10
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

The included user data starts placeholder web and app services so the infrastructure can be tested before wiring the real application artifacts. Replace the user-data bootstrap with the build and runtime commands for the upstream app when you are ready to deploy application code.

## Validation and automated tests

Run formatting, static validation, and the native Terraform tests locally:

```bash
terraform fmt -recursive
terraform init -backend=false
terraform validate
terraform test
```

The tests use Terraform mocked AWS and random providers plus mocked data
sources. They validate the planned Auto Scaling configuration without AWS
credentials, an AWS account, or provisioning any infrastructure.

> Cost note: this creates two NAT gateways, two load balancers, EC2 instances, and a Multi-AZ RDS database. Destroy demo environments when finished.

