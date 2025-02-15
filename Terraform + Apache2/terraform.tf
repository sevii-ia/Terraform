//configure the aws provider
provider "aws" {
    region = "eu-north-1"
    access_key = "YOUR_AWS_ACCESS_KEY_ID"
    secret_key = "YOUR_AWS_SECRET_ACCESS_KEY"
}

//create ec2 instance
resource "aws_instance" "EC2_Instance" {
    availability_zone = "eu-north-1a"
    ami = "ami-09a9858973b288bdd"
    instance_type = "t3.micro"
    key_name = "Terraform"
    vpc_security_group_ids = [aws_security_group.EC2_Security_Group.id]

    root_block_device {
        volume_size = 10
        volume_type = "gp3"
    }

    provisioner "file" {
        source      = "apache.sh"
        destination = "/tmp/apache.sh"

        connection {
            type        = "ssh"
            user        = "ubuntu"
            private_key = file("Terraform.pem")
            host        = self.public_ip
        }
    }

    provisioner "remote-exec" {
        inline = [
            "chmod +x /tmp/apache.sh",
            "sudo /tmp/apache.sh"
        ]

        connection {
            type        = "ssh"
            user        = "ubuntu"
            private_key = file("Terraform.pem")
            host        = self.public_ip
        }
    }
}

//create disk 
resource "aws_ebs_volume" "EBS_Volume" {
    availability_zone = "eu-north-1a"
    size = 10
}

//security group
resource "aws_security_group" "EC2_Security_Group" {
    name = "Terraform_Security_Group"
    description = "Allow SSH traffic"
    ingress {
        description = "Allow SSH traffic"
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
        description = "Allow HTTP traffic"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
}