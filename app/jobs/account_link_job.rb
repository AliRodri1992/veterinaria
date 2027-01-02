require 'net/smtp'

# Pass only account IDs and versions to the worker, never bearer tokens.
class AccountLinkJob < ApplicationJob
  queue_as :identity
  self.enqueue_after_transaction_commit = true
  self.log_arguments = false

  # Limit retries to connection failures and explicit temporary SMTP refusals.
  retry_on Net::OpenTimeout, Errno::ECONNREFUSED, Net::SMTPServerBusy, wait: 15.seconds, attempts: 3

  VERSIONS = { verification: :verification_version, email_change: :verification_version,
               recovery: :password_reset_version }.freeze

  def perform(id, purpose, version)
    user = self.class.recipient(id, purpose, version)
    return unless user

    AccountMailer.link(user, purpose).deliver_now
  end

  def self.recipient(id, purpose, version)
    User.find_by(id:, VERSIONS.fetch(purpose) => version)
  end

  def self.enqueue(user, purpose, **)
    return unless Authentication::AccountLinks.new(purpose).issue(user, **)

    perform_later(user.id, purpose, user.public_send(VERSIONS.fetch(purpose)))
  end
end
