# Pass only account IDs and versions to the worker, never bearer tokens.
class AccountLinkJob < ApplicationJob
  self.queue_adapter = :sidekiq unless Rails.env.local?
  self.log_arguments = false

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
