# Sujet qui reçoit les alarmes et les envoie par e-mail (chaque adresse doit confirmer son abonnement).
resource "aws_sns_topic" "alerts" {
  name              = "${var.name}-alerts"
  kms_master_key_id = var.kms_key_arn
}

resource "aws_sns_topic_subscription" "email" {
  for_each  = toset(var.alert_emails)
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = each.value
}

locals {
  # Une entrée par alarme : quelle mesure surveiller, et à partir de quand alerter.
  alarms = {
    site-errors-5xx = {
      namespace  = "AWS/ApplicationELB"
      metric     = "HTTPCode_Target_5XX_Count"
      statistic  = "Sum"
      dimensions = { LoadBalancer = var.public_alb_arn_suffix }
      threshold  = 10
      comparison = "GreaterThanThreshold"
    }
    frontend-unhealthy = {
      namespace  = "AWS/ApplicationELB"
      metric     = "UnHealthyHostCount"
      statistic  = "Maximum"
      dimensions = { LoadBalancer = var.public_alb_arn_suffix, TargetGroup = var.public_target_group_arn_suffix }
      threshold  = 0
      comparison = "GreaterThanThreshold"
    }
    backend-unhealthy = {
      namespace  = "AWS/ApplicationELB"
      metric     = "UnHealthyHostCount"
      statistic  = "Maximum"
      dimensions = { LoadBalancer = var.backend_alb_arn_suffix, TargetGroup = var.backend_target_group_arn_suffix }
      threshold  = 0
      comparison = "GreaterThanThreshold"
    }
    database-cpu = {
      namespace  = "AWS/RDS"
      metric     = "CPUUtilization"
      statistic  = "Average"
      dimensions = { DBInstanceIdentifier = var.db_identifier }
      threshold  = 80
      comparison = "GreaterThanThreshold"
    }
    database-disk-low = {
      namespace  = "AWS/RDS"
      metric     = "FreeStorageSpace"
      statistic  = "Minimum"
      dimensions = { DBInstanceIdentifier = var.db_identifier }
      threshold  = 10737418240 # 10 Go
      comparison = "LessThanThreshold"
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = local.alarms

  alarm_name          = "${var.name}-${each.key}"
  namespace           = each.value.namespace
  metric_name         = each.value.metric
  statistic           = each.value.statistic
  dimensions          = each.value.dimensions
  threshold           = each.value.threshold
  comparison_operator = each.value.comparison
  period              = 300
  evaluation_periods  = 2
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}
