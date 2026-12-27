# One verified membership at one branch. Never construct this from request parameters.
BranchAccess = Data.define(:user_id, :company_id, :branch_id, :role) do
  def initialize(user_id:, company_id:, branch_id:, role:)
    raise ArgumentError, 'Incomplete membership' unless [user_id, company_id, branch_id, role].all?(&:present?)

    super
  end
end
