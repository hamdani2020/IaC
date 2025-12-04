# Elastic IP Module
# Creates and manages AWS Elastic IP addresses

resource "aws_eip" "this" {
  count = var.eip_count

  domain = "vpc"

  tags = merge(
    var.tags,
    {
      Name        = "${var.name_prefix}-eip-${count.index + 1}"
      Environment = var.environment
      ManagedBy   = "terraform"
      Module      = "eip"
    },
    var.additional_tags
  )
}

resource "aws_eip_association" "this" {
  count = var.associate_to_instances ? var.eip_count : 0

  instance_id   = var.instance_ids[count.index]
  allocation_id = aws_eip.this[count.index].id

  depends_on = [aws_eip.this]
}
