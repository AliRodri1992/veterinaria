# Remove only closed or expired sessions and past audit events after their retention period.
class IdentityRetentionJob < ApplicationJob
  def perform
    self.class.cleanup(IdentityPolicy.limit(:retention_days).days.ago)
  end

  def self.cleanup(cutoff)
    LoginAttempt.where(created_at: ...cutoff).in_batches.delete_all
    Session.where(revoked_at: ...cutoff).or(Session.where(idle_expires_at: ...cutoff)).in_batches.delete_all
  end
end
