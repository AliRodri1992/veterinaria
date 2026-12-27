if Rails.env.in?(%w[development production staging])
  # Retain the engine's encrypted credentials when no environment override is provided.
  jobs = MissionControl::Jobs
  jobs.http_basic_auth_enabled = true
  jobs.http_basic_auth_user = ENV.fetch('MISSION_CONTROL_JOBS_USER', jobs.http_basic_auth_user)
  jobs.http_basic_auth_password = ENV.fetch('MISSION_CONTROL_JOBS_PASSWORD', jobs.http_basic_auth_password)
  jobs.filter_arguments = %w[password password_confirmation email token access_token refresh_token secret otp api_key]
end
