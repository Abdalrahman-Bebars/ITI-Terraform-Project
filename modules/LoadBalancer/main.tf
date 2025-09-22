resource "aws_lb" "load-balancer" {
  name               = var.LB-name
  internal           = var.internal
  load_balancer_type = "application"
  security_groups    = var.security-groups
  subnets            = var.subnet-ids

  tags = {
    Name = var.LB-name
  }
}


resource "aws_lb_target_group" "lb-target-group" {
  name     = "${var.LB-name}-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc-id
  tags = {
    Name = "${var.LB-name}-tg"
  }
}


resource "aws_lb_listener" "http-listener" {
  load_balancer_arn = aws_lb.load-balancer.arn
  port              = "80"
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.lb-target-group.arn
  }
}

resource "aws_lb_target_group_attachment" "lb-target-group-attachment" {
  count            = length(var.webserver-instance-ids)
  target_group_arn = aws_lb_target_group.lb-target-group.arn
  target_id        = var.webserver-instance-ids[count.index]
  port             = 80
}
