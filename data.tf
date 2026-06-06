data "aws_ami" "ubuntu" {
  owners = ["099720109477"]
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

data "aws_subnet" "k8s-controlplane" {
  filter {
    name   = "tag:Name"
    values = [ "My-Subnet-us-east-1c" ]
  }
}

data "aws_subnets" "k8s-worker" {
  filter {
    name   = "vpc-id"
    values = [ "vpc-08f38d7056353480d" ]
  }
  filter {
    name   = "availability-zone"
    values = ["us-east-1a", "us-east-1b"]
  }  
}
