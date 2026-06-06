# Terraform Kubernetes Cluster on AWS

Provision a Kubernetes cluster on AWS using Terraform, Kubeadm, Docker, and Calico.

## Prerequisites

- Terraform installed
- AWS CLI configured
- AWS IAM User with:
  - AmazonEC2FullAccess
  - AmazonS3FullAccess
  - iam:PassRole permission (if attaching an IAM role to EC2)

Example iam:PassRole permission:

```json
{
  "Effect": "Allow",
  "Action": "iam:PassRole",
  "Resource": "*"
}
```

## S3 Bucket

Create the following S3 bucket before deployment:

```text
k8s-join-command-s3-storage
```

## EC2 IAM Role

Create an IAM Role with S3 access and attach it to the EC2 instances.

Example role name:

```text
S3-Full-Access-For-EC2
```

## Clone Repository

```bash
git clone https://github.com/gangadhariy/Terraform-Kubernetes.git

cd Terraform-Kubernetes
```

## Configuration

Update the Terraform configuration as required:

- VPC ID
- Subnet IDs
- Key Pair Name
- Instance Type
- AMI ID
- IAM Role / Instance Profile
- S3 Bucket Name

## Deploy

Initialize Terraform:

```bash
terraform init
```

Review the plan:

```bash
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

## Verify

SSH into the Control Plane node and verify the cluster:

```bash
kubectl get nodes
```

Expected output:

```text
controlplane   Ready
worker-1       Ready
worker-2       Ready
```

## Cleanup

Destroy all resources:

```bash
terraform destroy
```