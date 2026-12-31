module Authorization
  # Only shipped functionality is enabled on installation.
  class Templates
    CODES = {
      'platform' => %w[super_admin platform_admin support_agent billing_manager platform_auditor],
      'company' => %w[company_owner company_admin company_manager accountant company_auditor],
      'branch' => %w[branch_manager veterinarian veterinary_assistant receptionist cashier inventory_manager
                     groomer laboratory_technician pharmacist]
    }.freeze
    RESERVED = CODES.values.flatten.freeze
    PROTECTED = %w[super_admin company_owner].freeze

    def self.install(&block)
      Role.transaction do
        CODES.each { |scope, codes| install_group(scope, codes, &block) }
      end
    end

    def self.install_group(scope, codes)
      codes.each do |code|
        yield code if block_given?
        keys = defaults(scope, code)
        role = install_role(scope, code, keys)
        synchronize(role, keys)
      end
    end

    def self.synchronize(role, keys)
      keys.each { |key| role.role_permissions.find_or_create_by!(permission_key: key) }
    end

    def self.install_role(scope, code, keys)
      Role.create_with(system_role: true, protected_role: PROTECTED.include?(code),
                       status: keys.empty? ? :inactive : :active)
          .find_or_create_by!(code:, scope_type: scope, company_id: nil)
    end

    def self.defaults(scope, code)
      return Catalog.keys(scope) if %w[super_admin company_owner company_admin branch_manager].include?(code)

      { 'platform_admin' => %w[platform_users.read platform_roles.read] }.fetch(code, [])
    end
  end
end
