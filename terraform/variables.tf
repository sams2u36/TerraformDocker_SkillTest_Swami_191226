variable "aws_region" {
  default = "ap-south-1" # Change to us-east-1 if preferred
}

variable "dockerhub_user" {
  description = "sams4u36"
  type        = string
}

variable "instance_type" {
  default = "t3.small"
}