# Fastmail email for donsan.org (email only; web stays on CloudFront)

resource "aws_route53_record" "mx" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = local.domain_name
  type            = "MX"
  ttl             = 3600
  allow_overwrite = true
  records = [
    "10 us1-smtp.messagingengine.com",
    "20 us2-smtp.messagingengine.com",
  ]
}

resource "aws_route53_record" "dkim" {
  for_each = toset(["fm1", "fm2", "fm3"])

  zone_id         = aws_route53_zone.main.zone_id
  name            = "${each.key}._domainkey.${local.domain_name}"
  type            = "CNAME"
  ttl             = 3600
  allow_overwrite = true
  records         = ["${each.key}.${local.domain_name}.dkim.fmhosted.com"]
}

resource "aws_route53_record" "spf" {
  zone_id         = aws_route53_zone.main.zone_id
  name            = local.domain_name
  type            = "TXT"
  ttl             = 3600
  allow_overwrite = true
  records         = ["v=spf1 include:spf.messagingengine.com ?all"]
}

resource "aws_route53_record" "dmarc" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "_dmarc.${local.domain_name}"
  type    = "TXT"
  ttl     = 3600
  records = ["v=DMARC1; p=none;"]
}
