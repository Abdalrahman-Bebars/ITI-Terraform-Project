output "public-lb-sg" {
  value = aws_security_group.pub-lb-sg.id
  
}

output "private-lb-sg" {
  value = aws_security_group.prv-lb-sg.id
  
}

output "public-web-sg" {
  value = aws_security_group.public-web-sg.id
  
}

output "private-web-sg" {
  value = aws_security_group.private-web-sg.id
  
}