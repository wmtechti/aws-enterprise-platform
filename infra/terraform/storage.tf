# S3 bucket for ticket attachments. Block ALL public access (good-practice
# baseline); app access via bucket policy / task role comes in a later step.
resource "aws_s3_bucket" "attachments" {
  bucket = "${local.name_prefix}-attachments"

  tags = {
    Name = "${local.name_prefix}-attachments"
  }
}

resource "aws_s3_bucket_versioning" "attachments" {
  bucket = aws_s3_bucket.attachments.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "attachments" {
  bucket = aws_s3_bucket.attachments.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
