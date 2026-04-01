resource "aws_codeartifact_repository" "external_stores" {
  for_each    = toset(var.external_connections)
  repository  = "${var.repository_name}-${replace(each.value, ":", "-")}"
  domain      = var.domain_name
  description = "Proxy for ${each.value}"

  external_connections {
    external_connection_name = each.value
  }
}

resource "aws_codeartifact_repository" "main" {
  repository  = var.repository_name
  domain      = var.domain_name
  description = var.repository_description

  dynamic "upstream" {
    for_each = aws_codeartifact_repository.external_stores
    content {
      repository_name = upstream.value.repository
    }
  }
}

data "aws_codeartifact_repository_endpoint" "npm" {
  domain     = var.domain_name
  repository = aws_codeartifact_repository.main.repository
  format     = "npm"
}

data "aws_codeartifact_repository_endpoint" "nuget" {
  domain     = var.domain_name
  repository = aws_codeartifact_repository.main.repository
  format     = "nuget"
}

resource "aws_codeartifact_domain_permissions_policy" "domain_access" {
  domain          = var.domain_name
  policy_document = data.aws_iam_policy_document.domain_policy.json
}

resource "aws_codeartifact_repository_permissions_policy" "repo_access" {
  domain          = var.domain_name
  repository      = aws_codeartifact_repository.main.repository
  policy_document = data.aws_iam_policy_document.repo_policy.json
}

data "aws_iam_policy_document" "domain_policy" {
  statement {
    sid    = "AllowCrossAccountToken"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = [for id in var.authorized_accounts : "arn:aws:iam::${id}:root"]
    }
    actions = [
      "codeartifact:GetAuthorizationToken",
      "sts:GetServiceBearerToken"
    ]
    resources = concat(
      [
        "arn:aws:codeartifact:${var.region}:${var.dev_account_id}:domain/${var.domain_name}"
      ],
      [
        aws_codeartifact_repository.main.arn
      ],
      [
        for r in aws_codeartifact_repository.external_stores : r.arn
      ]
    )
  }
}

data "aws_iam_policy_document" "repo_policy" {
  statement {
    sid    = "AllowCrossAccountPackageAccess"
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = [for id in var.authorized_accounts : "arn:aws:iam::${id}:root"]
    }
    actions = [
      "codeartifact:DescribePackageVersion",
      "codeartifact:DescribeRepository",
      "codeartifact:GetPackageVersionAsset",
      "codeartifact:GetRepositoryEndpoint",
      "codeartifact:ReadFromRepository",
      "codeartifact:PublishPackageVersion",
      "codeartifact:PutPackageMetadata"
    ]
    resources = [aws_codeartifact_repository.main.arn]
  }
}
