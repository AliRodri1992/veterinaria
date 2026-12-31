class AddRoleReferenceIndexToBranchMemberships < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    add_index :branch_memberships, %i[company_id branch_id id], unique: true,
                                                                name: :branch_assignment_target,
                                                                algorithm: :concurrently
  end
end
