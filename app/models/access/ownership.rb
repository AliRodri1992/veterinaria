module Access
  # Serialize owner removals on the tenant row.
  class Ownership
    def self.last?(company_id, user_id)
      company = Company.lock.find_by(id: company_id)
      company&.active? && !company.company_memberships.owners.where.not(user_id: user_id).exists?
    end

    def self.required?(user)
      user.company_memberships.owners.order(:company_id).pluck(:company_id).any? { |id| last?(id, user.id) }
    end
  end
end
