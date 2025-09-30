resource "tls_private_key" "key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "key_pair" {
  key_name   = "key"
  public_key = tls_private_key.key.public_key_openssh


}

resource "local_file" "private_key" {
  filename        = "${path.module}/key.pem"
  content         = tls_private_key.key.private_key_pem
  file_permission = "0600"
}

resource "aws_instance" "frontend_server" {
  #depends_on    = [module.vpc.public_internet_gateway]
  ami           = "ami-0d53d72369335a9d6" # Ubuntu 22.04 free tier ami in us-west-1
  instance_type = "t3.micro"
  key_name      = aws_key_pair.key_pair.key_name

  subnet_id              = module.vpc.public_subnets[0]
  vpc_security_group_ids = [module.frontend_security_group.security_group_id]

}

resource "aws_instance" "backend_server" {
  availability_zone      = "us-west-1a"
  private_ip             = "172.16.101.10"
  ami                    = "ami-0d53d72369335a9d6" # Ubuntu 22.04 free tier ami in us-west-1
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.private_subnets[0]
  key_name               = aws_key_pair.key_pair.key_name
  vpc_security_group_ids = [module.backend_security_group.security_group_id]
  user_data              = file("${path.module}/install_backend.sh")

}

output "public_instance_public_ip" {
  value = aws_instance.frontend_server.public_ip
}
output "private_key_pem" {
  value     = tls_private_key.key.private_key_pem
  sensitive = true
}

output "rds_address" {
  value = module.db.db_instance_address
}