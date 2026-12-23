resource "aws_s3_bucket" "pweb" {
  bucket = local.domain_name
}

# Why: tightened only after the public policy is gone, or AWS rejects the change
resource "aws_s3_bucket_public_access_block" "pweb_block" {
  bucket = aws_s3_bucket.pweb.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [aws_s3_bucket_policy.pweb_policy]
}

# Why: referencing the distribution ARN keeps public reads until CloudFront signs its requests
resource "aws_s3_bucket_policy" "pweb_policy" {
  bucket = aws_s3_bucket.pweb.bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "CloudFrontRead"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.pweb.arn}/*"
        Condition = {
          StringEquals = { "AWS:SourceArn" = aws_cloudfront_distribution.cdn.arn }
        }
      }
    ]
  })
}
