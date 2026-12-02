# Bucket qui reçoit les journaux d'accès des load balancers.
# Depuis 2023, AWS chiffre tout nouveau bucket par défaut.
resource "aws_s3_bucket" "this" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Les journaux sont effacés automatiquement après expiration_days jours.
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  rule {
    id     = "expiration"
    status = "Enabled"
    filter {}
    expiration {
      days = var.expiration_days
    }
  }
}

# Autorise le service Load Balancer d'AWS à écrire dans le bucket.
data "aws_elb_service_account" "this" {}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = data.aws_elb_service_account.this.arn }
      Action    = "s3:PutObject"
      Resource  = "${aws_s3_bucket.this.arn}/*"
    }]
  })
}
