# ------------------------------------------------------------------------------
# Bucket Policy — deny non-SSL access
# ------------------------------------------------------------------------------

data "aws_iam_policy_document" "ssl_only" {
  statement {
    sid     = "DenyNonSSLAccess"
    effect  = "Deny"
    actions = ["s3:*"]
    resources = [
      aws_s3_bucket.this.arn,
      "${aws_s3_bucket.this.arn}/*",
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.ssl_only.json

  depends_on = [aws_s3_bucket_public_access_block.this]
}
