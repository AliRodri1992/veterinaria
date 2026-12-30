module Authentication
  # Called while the account row is locked by SignIn.
  class Sessions
    def self.issue(user, remember:, **metadata)
      records = user.sessions
      enforce_limit(records)
      token = SecureRandom.urlsafe_base64(32)
      record = records.create!(**metadata, **dates(remember), remember_me: remember,
                                                              token_digest: Digest::SHA256.hexdigest(token))
      [record, token]
    end

    def self.enforce_limit(records)
      records.live.order(last_activity_at: :desc, id: :desc).drop(IdentityPolicy.limit(:maximum_sessions) - 1)
             .each { |old| old.revoke(:session_limit) }
    end

    def self.dates(remember)
      now = Time.current
      lifetime = remember ? IdentityPolicy.limit(:remember_days).days : IdentityPolicy.limit(:lifetime_hours).hours
      { authenticated_at: now, last_activity_at: now, expires_at: now + lifetime,
        idle_expires_at: now + idle(remember) }
    end

    def self.idle(remember)
      { true => IdentityPolicy.limit(:remember_idle_hours).hours,
        false => IdentityPolicy.limit(:idle_minutes).minutes }.fetch(remember)
    end

    def self.resume(token)
      return if token.blank?

      record = Session.live.joins(:user).merge(User.active).find_by(token_digest: Digest::SHA256.hexdigest(token))
      return unless record

      refresh(record) if record.last_activity_at < IdentityPolicy.limit(:activity_minutes).minutes.ago
      record if record.state == :active
    end

    def self.refresh(record)
      record.with_lock do
        next unless record.state == :active

        now = Time.current
        record.update!(last_activity_at: now, idle_expires_at: [now + idle(record.remember_me), record.expires_at].min)
      end
    end
  end
end
