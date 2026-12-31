module Access
  # Always rebuild the effective grants from the database, including both validity windows.
  class Directory
    PORTALS = { admin: 0, app: 1, portal: 2 }.freeze

    def initialize(user_id)
      @user_id = user_id
    end

    def assignments
      memberships = CompanyMembership.effective.where(user_id: @user_id, company_id: Company.active.select(:id))
      BranchMembership.effective.where(company_membership_id: memberships.select(:id),
                                       branch_id: Branch.active.select(:id))
    end

    def companies
      Company.active.where(id: assignments.select(:company_id)).order(:name, :id)
    end

    def branches(company_id)
      Branch.active.where(id: assignments.where(company_id: company_id).select(:branch_id)).order(:name, :id)
    end

    def portals
      return [] unless User.active.exists?(@user_id)

      grants
    end

    def grants
      result = []
      result << 'admin' if PlatformMembership.active.exists?(user_id: @user_id)
      result << 'app' if assignments.exists?
      result << 'portal' if Guardian.active.exists?(user_id: @user_id)
      result
    end

    def allows?(context, **options)
      return true if context.empty?

      portal, company_id, branch_id = context.deconstruct
      return false unless portals.include?(portal)
      return !company_id && !branch_id unless portal == 'app'

      clinic?(company_id, branch_id) || (options[:partial] && preference?(company_id, branch_id))
    end

    private

    def clinic?(company_id, branch_id)
      company_id && branch_id && branches(company_id).exists?(branch_id)
    end

    def preference?(company_id, branch_id)
      !branch_id && (!company_id || companies.exists?(company_id))
    end
  end
end
