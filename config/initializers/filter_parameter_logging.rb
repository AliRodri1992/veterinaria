# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.
Rails.application.config.filter_parameters += %i[
  passw email secret token _key crypt salt certificate otp ssn cvv cvc
]
Rails.application.config.filter_parameters += %i[identifier_digest credential verification_code]
Rails.application.config.filter_parameters += %i[waitlist_entry full_name clinic phone note search]
