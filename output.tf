output "vm_name" {
  value = aws_instance.vm1.tags
}

output "vm_publicip" {
  value = "Public IP: ${aws_instance.vm1.public_ip}"
}

output "vm_privateip" {
  value = "Private IP: ${aws_instance.vm1.private_ip}"
}

output "vm_state" {
  value = "VM State: ${aws_instance.vm1.instance_state}"
}