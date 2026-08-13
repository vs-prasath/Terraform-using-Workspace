resource "aws_instance" "Terraform" {
  ami           = var.ami_ids
  instance_type = var.instance_type


tags = {
    Name = "${var.name}-${terraform.workspace}"
  }
}