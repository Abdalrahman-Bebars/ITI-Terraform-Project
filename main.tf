resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "main"
  }
}

resource "aws_key_pair" "deployer_key" {
  key_name   = "deployer-key"
  public_key = file("deployer-key.pub")
  tags = {
    Name = "deployer-key"
  }
}

module "Network" {
  source = "./modules/Network"
  vpc_id = aws_vpc.main.id

  subnet_name        = ["public-subnet-1", "public-subnet-2", "private-subnet-1", "private-subnet-2"]
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1a", "us-east-1b"]
  subnet_cidr        = ["10.0.0.0/24", "10.0.2.0/24", "10.0.1.0/24", "10.0.3.0/24"]
  map_public_ip      = [true, true, false, false]
}

module "security-group" {
  source = "./modules/SecurityGroup"
  vpc_id = aws_vpc.main.id
}

module "private-webserver" {
  source            = "./modules/WebServer"
  instance-type     = "t3.micro"
  pair-key          = aws_key_pair.deployer_key.key_name
  ec2-instance-name = ["prv-1", "prv-2"]
  subnet-id         = [module.Network.subnet[2], module.Network.subnet[3]]
  security-group    = [module.security-group.private-web-sg]
  user_data         = <<-EOF
#!/bin/bash
dnf update -y
dnf install -y nginx
echo "<h1>Hello from Private Web Server $(hostname)</h1>" > /usr/share/nginx/html/index.html
    systemctl enable nginx
    systemctl restart nginx
    EOF
}

module "private-load-balancer" {
  source          = "./modules/LoadBalancer"
  LB-name         = "private-lb"
  vpc-id          = aws_vpc.main.id
  internal        = true
  subnet-ids      = [module.Network.subnet[2], module.Network.subnet[3]]
  security-groups = [module.security-group.private-lb-sg]
  webserver-instance-ids = [
    module.private-webserver.instance-ids[0],
    module.private-webserver.instance-ids[1]
  ]
}
module "public-webserver" {
  source            = "./modules/WebServer"
  instance-type     = "t3.micro"
  pair-key          = aws_key_pair.deployer_key.key_name
  ec2-instance-name = ["pub-1", "pub-2"]
  subnet-id         = [module.Network.subnet[0], module.Network.subnet[1]]
  security-group    = [module.security-group.public-web-sg]
  user_data         = <<-EOF
#!/bin/bash
dnf update -y
dnf install -y nginx

# Create reverse proxy config
cat > /etc/nginx/conf.d/reverse-proxy.conf <<EOL
server {
  listen 80;

  # Health check endpoint
  location /health {
    return 200 'OK';
    add_header Content-Type text/plain;
  }

  # Proxy to private load balancer
  location / {
    proxy_pass http://${module.private-load-balancer.lb-dns}/;
    proxy_set_header Host \$host;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
  }
}
EOL

systemctl enable nginx
systemctl restart nginx
EOF
}


module "public-load-balancer" {
  source          = "./modules/LoadBalancer"
  LB-name         = "public-lb"
  vpc-id          = aws_vpc.main.id
  internal        = false
  subnet-ids      = [module.Network.subnet[0], module.Network.subnet[1]]
  security-groups = [module.security-group.public-lb-sg]
  webserver-instance-ids = [
    module.public-webserver.instance-ids[0],
    module.public-webserver.instance-ids[1]
  ]
}


resource "null_resource" "write_public_ips" {
  provisioner "local-exec" {
    command = <<EOT
echo "public-ip1 ${module.public-webserver.instance_public_ips[0]}" > all-ips.txt
echo "public-ip2 ${module.public-webserver.instance_public_ips[1]}" >> all-ips.txt
EOT
  }
}

terraform {
    backend "s3" {
        bucket         = "my-terraform-state-bucket-lab3-001"
        key            = "terraform.tfstate"
        region         = "us-east-1"
        use_lockfile   = true
        encrypt        = true
    }
}




output "load-balancer-dns" {
  value = module.public-load-balancer.lb-dns
}

