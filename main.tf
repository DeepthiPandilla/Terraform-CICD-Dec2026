# RSA key of size 4096 bits
resource "tls_private_key" "rsa-4096-example" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "deployer" {
  key_name   = var.aws_keypair
  public_key = tls_private_key.rsa-4096-example.public_key_openssh
  depends_on = [ tls_private_key.rsa-4096-example ]
}

#storing private key
resource "local_file" "deepthi_keyfile" {
  content = tls_private_key.rsa-4096-example.private_key_pem
  filename = "${path.module}/${var.aws_keypair}.pem"
  depends_on = [ aws_key_pair.deployer ]
}

resource "aws_instance" "vm1" {
  ami           = var.aws_ami_id
  instance_type = var.aws_instance_type
  key_name = var.aws_keypair
  vpc_security_group_ids = [aws_security_group.allow_tls.id]
  region = var.aws_region_name

tags = {
    Name = var.vm_name
}

# lets use provisioner to install httpd software
  provisioner "remote-exec" {
    inline = [
      "sudo dnf install httpd -y",
      "sudo systemctl enable --now httpd"
     ]
  }
  # define connection to connect vm
  connection {
    type = "ssh"
    user = "ec2-user"
    host = self.public_ip
    timeout = "3m"
    private_key = file("${path.module}/${var.aws_keypair}.pem")
  }
depends_on = [ aws_key_pair.deployer ]
}

resource "local_file" "output_file" {
  content  = "Public IP: ${aws_instance.vm1.public_ip} \nVM State: ${aws_instance.vm1.instance_state}"
  filename = "output.txt"
}

data "aws_vpc" "selected" {
  id = var.vpc_existing_id
}

resource "aws_security_group" "allow_tls" {
  name        = "allow_tls-${var.vm_name}"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = data.aws_vpc.selected.id
 
  tags = {
    Name = "security-${var.vm_name}"
  }
}


# adding ingress rule to security group we created above
 
resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0" # allow from everywhere
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

#allow port 22 

resource "aws_vpc_security_group_ingress_rule" "allow_22port" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0" # allow from everywhere
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}


#allow all egress (outgoing) connnections for ipv4

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}


#allow all egress (outgoing) connnections for ipv6

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv6" {
  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}