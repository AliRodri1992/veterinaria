module Waitlist
  # The database arbitrates simultaneous submissions. Never overwrite an earlier request.
  class Register
    def self.call(entry, fields)
      return true if fields[:website].present?

      entry.notice_version = Campaign.version
      entry.consented_at = Time.current if fields[:consent] == '1'
      persist(entry) { yield entry }
    end

    def self.duplicate?(errors)
      errors.delete(:email, :taken)
      errors.empty?
    end

    def self.persist(entry)
      return duplicate?(entry.errors) unless entry.save

      yield
      true
    rescue ActiveRecord::RecordNotUnique
      true
    end
  end
end
