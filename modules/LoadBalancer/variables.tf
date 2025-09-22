variable "LB-name" {}
variable "subnet-ids" {}
variable "security-groups" {}
variable "vpc-id" {}
variable "webserver-instance-ids" {
  type = list(string)
}
variable "internal" {}