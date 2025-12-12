# main.tf

# Configure the AWS Provider (adjust region as needed)
provider "aws" {
  region = "us-east-1"
}

# 1. Generate an RSA private key locally
resource "tls_private_key" "nautilus_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# 2. Save the generated private key to the local filesystem
resource "local_file" "private_key_file" {
  content  = tls_private_key.nautilus_key.private_key_pem
  filename = "/home/bob/nautilus-kp.pem"
  # Optional: set file permissions for security (e.g., 0400 for read-only by owner)
  file_permission = "0400" 
}

# 3. Import the generated public key into AWS as an EC2 Key Pair
resource "aws_key_pair" "nautilus_kp" {
  key_name   = "nautilus-kp"
  public_key = tls_private_key.nautilus_key.public_key_openssh
}

# Optional Output: Display the name of the created key pair after apply
output "key_pair_name" {
  value = aws_key_pair.nautilus_kp.key_name
}

# Optional Output: Display location where the private key is saved
output "private_key_path" {
  value = local_file.private_key_file.filename
}
