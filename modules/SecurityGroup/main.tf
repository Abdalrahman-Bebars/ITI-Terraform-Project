resource "aws_security_group" "pub-lb-sg" {
  name        = "public-LB-sg"
  description = "Allow HTTP inbound traffic"
  vpc_id      = var.vpc_id
  
  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24", "10.0.2.0/24"]
  }

  tags = {
    Name = "public-LB-sg"
  }
}

resource "aws_security_group" "public-web-sg" {
  name        = "public-web-sg"
  description = "public SG for EC2 instances"
  vpc_id      = var.vpc_id

  
  ingress {
    description     = "Allow HTTP from web-sg"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.pub-lb-sg.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "public-web-sg"
  }
}

resource "aws_security_group" "prv-lb-sg" {
  name        = "private-LB-sg"
  description = "Allow HTTP inbound traffic from public-web-sg"
  vpc_id      = var.vpc_id
  
  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [aws_security_group.public-web-sg.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.0.1.0/24", "10.0.3.0/24"]
  }

  tags = {
    Name = "private-LB-sg"
  }
}

resource "aws_security_group" "private-web-sg" {
  name        = "private-web-sg"
  description = "private SG for EC2 instances using NAT"
  vpc_id      = var.vpc_id

  
  ingress {
    description     = "Allow HTTP from web-sg"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.prv-lb-sg.id]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "public-web-sg"
  }
}