mock_provider "aws" {}
mock_provider "random" {}

override_data {
  target = data.aws_availability_zones.available
  values = {
    names = ["us-east-1a", "us-east-1b"]
  }
}

override_data {
  target = data.aws_ami.al2023
  values = {
    id = "ami-0123456789abcdef0"
  }
}

run "default_asg_capacities" {
  command = plan

  assert {
    condition     = aws_autoscaling_group.web.min_size == 2 && aws_autoscaling_group.web.desired_capacity == 2 && aws_autoscaling_group.web.max_size == 4
    error_message = "The web Auto Scaling Group must use its default capacities."
  }

  assert {
    condition     = aws_autoscaling_group.app.min_size == 2 && aws_autoscaling_group.app.desired_capacity == 2 && aws_autoscaling_group.app.max_size == 4
    error_message = "The application Auto Scaling Group must use its default capacities."
  }
}

run "target_tracking_cpu_policies" {
  command = plan

  assert {
    condition     = aws_autoscaling_policy.web_cpu.policy_type == "TargetTrackingScaling" && aws_autoscaling_policy.web_cpu.target_tracking_configuration[0].predefined_metric_specification[0].predefined_metric_type == "ASGAverageCPUUtilization" && aws_autoscaling_policy.web_cpu.target_tracking_configuration[0].target_value == 55
    error_message = "The web CPU policy must target ASGAverageCPUUtilization at 55 percent."
  }

  assert {
    condition     = aws_autoscaling_policy.app_cpu.policy_type == "TargetTrackingScaling" && aws_autoscaling_policy.app_cpu.target_tracking_configuration[0].predefined_metric_specification[0].predefined_metric_type == "ASGAverageCPUUtilization" && aws_autoscaling_policy.app_cpu.target_tracking_configuration[0].target_value == 60
    error_message = "The application CPU policy must target ASGAverageCPUUtilization at 60 percent."
  }
}

run "rolling_instance_refresh" {
  command = plan

  assert {
    condition     = aws_autoscaling_group.web.default_instance_warmup == 300 && aws_autoscaling_group.web.health_check_grace_period == 300 && aws_autoscaling_group.web.instance_refresh[0].strategy == "Rolling" && aws_autoscaling_group.web.instance_refresh[0].preferences[0].min_healthy_percentage == 90 && aws_autoscaling_group.web.instance_refresh[0].preferences[0].max_healthy_percentage == 110 && aws_autoscaling_group.web.instance_refresh[0].preferences[0].instance_warmup == "300" && aws_autoscaling_group.web.instance_refresh[0].preferences[0].skip_matching
    error_message = "The web tier must use the configured rolling refresh safeguards."
  }

  assert {
    condition     = aws_autoscaling_group.app.default_instance_warmup == 300 && aws_autoscaling_group.app.health_check_grace_period == 300 && aws_autoscaling_group.app.instance_refresh[0].strategy == "Rolling" && aws_autoscaling_group.app.instance_refresh[0].preferences[0].min_healthy_percentage == 90 && aws_autoscaling_group.app.instance_refresh[0].preferences[0].max_healthy_percentage == 110 && aws_autoscaling_group.app.instance_refresh[0].preferences[0].instance_warmup == "300" && aws_autoscaling_group.app.instance_refresh[0].preferences[0].skip_matching
    error_message = "The application tier must use the configured rolling refresh safeguards."
  }
}

run "invalid_capacity_combination_is_rejected" {
  command = plan

  variables {
    web_min_capacity     = 3
    web_desired_capacity = 2
    web_max_capacity     = 2
  }

  expect_failures = [aws_autoscaling_group.web]
}

run "invalid_cpu_target_is_rejected" {
  command = plan

  variables {
    app_target_cpu_utilization = 101
  }

  expect_failures = [var.app_target_cpu_utilization]
}

