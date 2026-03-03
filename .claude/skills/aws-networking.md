---
paths:
  - "infra/networking/**"
  - "terraform/modules/vpc/**"
  - "infra/**/security-group*"
---
# Skill: AWS Networking

## When This Applies
VPC design, subnet strategy, security groups, NACLs, load balancers, DNS, transit gateway.

## Core Patterns
- /16 CIDR for production VPCs (65K IPs, room to grow)
- 3-tier subnets: public (ALB), private (compute), isolated (data)
- One subnet per AZ per tier (3 AZs = 9 subnets minimum)
- NAT Gateway per AZ for high availability (not shared)
- VPC Flow Logs enabled to S3 or CloudWatch
- Security groups for instance-level, NACLs for subnet-level backup
- VPC endpoints for S3, DynamoDB, and frequently used AWS services

## Anti-Patterns
- /24 VPCs in production (only 254 IPs — will run out)
- Single NAT Gateway for all AZs (single point of failure)
- Security groups with 0.0.0.0/0 ingress (except ALB on 443)
- Overlapping CIDRs across VPCs (breaks peering/transit gateway)
- Public subnets for databases or internal services

## Gotchas
- Cross-AZ data transfer costs $0.01/GB — adds up at scale
- Security groups are stateful, NACLs are stateless
- You can't resize a VPC CIDR — plan for growth upfront
- Route table associations are per-subnet, not per-VPC
- ALB requires at least 2 AZs, NLB requires at least 1

## Security Considerations
- Default deny on NACLs for isolated subnets
- VPC endpoints eliminate need for internet access to AWS services
- Private subnets must use NAT Gateway for outbound internet
- Enable GuardDuty for VPC threat detection

## Reference Commands
- `aws ec2 describe-vpcs --region us-east-1`
- `aws ec2 describe-subnets --filters "Name=vpc-id,Values=vpc-xxx"`
- `aws ec2 describe-security-groups --group-ids sg-xxx`
- `aws ec2 describe-flow-logs`
