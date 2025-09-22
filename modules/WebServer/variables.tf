variable "ec2-instance-name" {}
variable "instance-type" {}
variable "pair-key" {}
variable "security-group" {
    type = list(string)
}
variable "subnet-id" {}
variable "user_data" {}
