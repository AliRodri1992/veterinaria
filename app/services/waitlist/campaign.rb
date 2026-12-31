module Waitlist
  # Never collect personal details against the local example notice in production.
  class Campaign
    def self.notice
      ENV.fetch('WAITLIST_PRIVACY_URL', '').strip
    end

    def self.version
      ENV.fetch('WAITLIST_PRIVACY_VERSION', Rails.env.local? ? 'demo' : '')
    end

    def self.open?
      local = Rails.env.local?
      return false unless ENV.fetch('WAITLIST_ENABLED', local.to_s) == 'true'
      return true if local && notice.empty?

      version.present? && %r{\Ahttps://[^/\s]+}.match?(notice)
    end
  end
end
