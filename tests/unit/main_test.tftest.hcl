# Unit Tests for tf-atom-apigateway-stage-aws
#
# These tests use a mock AWS provider — no real AWS calls are made.
# Run with:      terraform test -test-directory=tests/unit
# Run verbose:   terraform test -test-directory=tests/unit -verbose
#
# Assertions target plan-KNOWN values only (the tf-label id string,
# input pass-throughs, the enabled flag). Computed attributes such as
# the stage arn / id / invoke_url are unknown under a mock provider,
# so they are only asserted to be null on the disabled path.

mock_provider "aws" {}

variables {
  # tf-label required inputs
  namespace = "eg"
  stage     = "test"
  name      = "thing"

  # module's own required inputs (no defaults)
  rest_api_id                = "abcd1234ef"
  deployment_id              = "dep123xyz"
  access_log_destination_arn = "arn:aws:logs:us-east-1:123456789012:log-group:/aws/apigateway/eg-test-thing"
}

# ---------------------------------------------------------------------------
# Test: module is enabled by default and produces the tf-label id
# ---------------------------------------------------------------------------
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should be enabled by default (output.enabled must be true)."
  }

  assert {
    condition     = module.this.id == "eg-test-thing"
    error_message = "tf-label id should be 'eg-test-thing' from namespace/stage/name."
  }

  assert {
    condition     = length(aws_api_gateway_stage.this) == 1
    error_message = "Exactly one aws_api_gateway_stage should be planned when enabled."
  }
}

# ---------------------------------------------------------------------------
# Test: disabled module creates nothing
# ---------------------------------------------------------------------------
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = output.enabled == false
    error_message = "output.enabled must be false when enabled = false."
  }

  assert {
    condition     = output.id == null
    error_message = "output.id must be null when the module is disabled."
  }

  assert {
    condition     = length(aws_api_gateway_stage.this) == 0
    error_message = "No aws_api_gateway_stage should be planned when disabled."
  }
}
