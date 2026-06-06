locals {
  worker_subnets = {
    worker-1 = data.aws_subnets.k8s-worker.ids[0]
    worker-2 = data.aws_subnets.k8s-worker.ids[1]
  }
}

resource "aws_instance" "Controlplane" {
  ami = data.aws_ami.ubuntu.id
  instance_type = "c7i-flex.large"
  iam_instance_profile = "S3-Full-Access-For-EC2"
  key_name = "Devops-learn"
  vpc_security_group_ids = [ "sg-02b2100a98a697d11" ]
  subnet_id = data.aws_subnet.k8s-controlplane.id
  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }
  tags = {
    Name = "Controlplane"
  }
  connection {
    user        = "ubuntu"
    type        = "ssh"
    private_key = file("C:\\Users\\RCC\\Desktop\\my-work\\AWS\\Devops-learn.pem")
    host        = self.public_ip
  }
  provisioner "remote-exec" {
    script = "${path.module}/k8s-cp.sh"
  }
}

resource "aws_instance" "Workernodes" {
  depends_on = [ aws_instance.Controlplane ]
  for_each = local.worker_subnets
    ami = data.aws_ami.ubuntu.id
    iam_instance_profile = "S3-Full-Access-For-EC2"
    vpc_security_group_ids = [ "sg-02b2100a98a697d11" ]
    instance_type = "c7i-flex.large"
    key_name = "Devops-learn"
    subnet_id = each.value
    root_block_device {
      volume_size = 30
      volume_type = "gp3"
    }
    tags = {
      Name = each.key
    }
  connection {
    user        = "ubuntu"
    type        = "ssh"
    private_key = file("C:\\Users\\RCC\\Desktop\\my-work\\AWS\\Devops-learn.pem")
    host        = self.public_ip
  }
  provisioner "remote-exec" {
    script = "${path.module}/k8s-wn.sh"
  }    
}