module Access
  # Remove obsolete selections without ending unrelated personal sessions.
  class Invalidator
    def self.call(user_id)
      Session.live.where(user_id: user_id).where.not(current_portal: nil).find_each do |record|
        record.with_lock { record.clear_context if record.state == :active && !record.authorized_context? }
      end
      clear_preference(user_id)
    end

    def self.clear_preference(user_id)
      settings = UserSetting.find_by(user_id: user_id)
      settings&.with_lock { settings.clear_context unless settings.authorized_context? }
    end

    def self.company(id)
      CompanyMembership.where(company_id: id).pluck(:user_id).each { |user_id| call(user_id) }
    end
  end
end
