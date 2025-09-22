data "aws_ami" "amazon_linux_2023" {
  owners = ["amazon"]

  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-*-kernel-6.1-x86_64"]
  }
}

resource "aws_instance" "web" {
  count         = length(var.ec2-instance-name)
  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance-type
  # key_name      = var.pair-key
  tags = {
    Name = var.ec2-instance-name[count.index]
  }
  subnet_id = var.subnet-id[count.index]

  vpc_security_group_ids = var.security-group

  user_data = var.user_data
}
