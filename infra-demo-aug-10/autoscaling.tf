resource "aws_autoscaling_policy" "web_cpu" {
  name                   = "${local.name_prefix}-web-cpu-target-tracking"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = var.web_target_cpu_utilization
  }
}

resource "aws_autoscaling_policy" "app_cpu" {
  name                   = "${local.name_prefix}-app-cpu-target-tracking"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = var.app_target_cpu_utilization
  }
}

