module Access
  # Resolve a unique or preferred workspace after authentication.
  class Resolver
    DASHBOARDS = { 'app' => :app_dashboard, 'admin' => :admin_dashboard, 'portal' => :portal_dashboard }.freeze

    def initialize(record)
      @record = record
      @directory = record.directory
    end

    def destination
      options = @directory.portals
      return :account if options.empty?

      resolve(options, @record.user.user_setting.login_preference)
    end

    def self.only(options)
      options.first if options.size == 1
    end

    private

    def resolve(options, preference)
      portal = preference.portal || Resolver.only(options)
      return :select_portal unless portal
      return clinic(preference) if portal == 'app'

      enter(Context.new(portal, nil, nil))
    end

    def clinic(preference)
      company_id = preference.company_id || Resolver.only(@directory.companies.limit(2).ids)
      return :select_company unless company_id

      branch_id = preference.branch_id || Resolver.only(@directory.branches(company_id).limit(2).ids)
      return { controller: 'spaces', action: 'branches', company: Company.find(company_id).public_id } unless branch_id

      enter(Context.new('app', company_id, branch_id))
    end

    def enter(context)
      Switcher.new(@record).call(context)
      DASHBOARDS.fetch(context.portal)
    end
  end
end
