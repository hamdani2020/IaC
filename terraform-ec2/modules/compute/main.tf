data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

resource "aws_instance" "backend" {
  count = var.instance_count

  ami           = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance_type

  subnet_id = var.subnet_ids[count.index % length(var.subnet_ids)]

  vpc_security_group_ids = var.security_group_ids

  iam_instance_profile = var.iam_instance_profile_name

  key_name = var.key_name != "" ? var.key_name : null

  root_block_device {
    volume_type           = var.root_volume_type
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true

    tags = merge(
      var.tags,
      {
        Name        = "winno8-${var.environment}-backend-${count.index + 1}-root"
        Environment = var.environment
        Project     = "winno8"
        ManagedBy   = "terraform"
        Module      = "compute"
      }
    )
  }

  user_data = file("${path.module}/user-data.sh")

  monitoring = var.enable_detailed_monitoring

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes = [
      ami,
    ]
  }

  tags = merge(
    var.tags,
    {
      Name        = "winno8-${var.environment}-backend-${count.index + 1}"
      Environment = var.environment
      Project     = "winno8"
      ManagedBy   = "terraform"
      Module      = "compute"
      Role        = "backend"
    }
  )
}



