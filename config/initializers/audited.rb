Audited.config do |config|
  config.current_user_method = :current_user
  config.ignored_attributes |= %w[
    password password_confirmation password_digest encrypted_password
    reset_password_token remember_token confirmation_token unlock_token
    token identifier_digest token_digest access_token refresh_token api_key api_key_digest
    secret client_secret otp_secret otp_secret_key recovery_codes
  ]
end
