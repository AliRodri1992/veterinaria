# One verified membership at one branch. Never construct this from request parameters.
BranchAccess = Data.define(:user_id, :company_id, :branch_id, :role) do
  def initialize(user_id:, company_id:, branch_id:, role:)
    ids = [user_id, company_id, branch_id]
    raise ArgumentError, 'Invalid membership IDs' unless ids.all? { |id| id.is_a?(Integer) && id.positive? }
    raise ArgumentError, 'Invalid membership role' unless role.is_a?(Symbol) || (role.is_a?(Array) && role.all?(Symbol))

    super
  end
end
