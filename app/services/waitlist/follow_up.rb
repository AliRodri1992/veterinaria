module Waitlist
  # Only redeeming the latest invitation can enable a preview.
  class FollowUp
    # The selected outcome is not allowed for this entry.
    class Invalid < StandardError
    end

    def self.options(entry)
      return [] if entry.cancelled?

      states = %w[contacted invited uninterested cancelled]
      states << 'converted' if entry.enabled?
      states.unshift(entry.status).uniq
    end

    def self.call(entry, changes)
      entry.with_lock do
        raise ActiveRecord::StaleObjectError unless entry.lock_version.to_s == changes[:version].to_s

        apply(entry, changes[:status], changes[:note].to_s.strip)
      end
    end

    def self.apply(entry, status, note)
      raise Invalid unless options(entry).include?(status) && note.length <= 1000

      entry.audit_comment = note.presence
      entry.invitation = SecureRandom.uuid if status == 'invited'
      entry.update!(status:, followed_at: Time.current)
    end
  end
end
