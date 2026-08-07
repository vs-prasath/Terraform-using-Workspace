resource "aws_instance" "Terraform" {
  ami           = var.ami_ids
  instance_type = terraform.workspace == "prod" ? "t3.medium" : "t3.micro"


tags = {
    Name = "${var.name}-${terraform.workspace}"
  }
}