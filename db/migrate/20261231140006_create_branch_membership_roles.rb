class CreateBranchMembershipRoles < ActiveRecord::Migration[8.1]
  def change
    create_table :branch_membership_roles do |table|
      table.timestamps
      table.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
      assignment(table)
      tenant(table)
      history(table)
      revocation(table)
    end
  end

  private

  def assignment(table)
    table.bigint :role_id, null: false
    table.bigint :tenant_key, default: 0, null: false
    table.integer :scope_type, default: 2, null: false
    table.integer :status, default: 0, null: false
    table.foreign_key :roles, column: %i[role_id scope_type tenant_key], primary_key: %i[id scope_type tenant_key]
    table.index %i[role_id scope_type tenant_key]
    table.check_constraint <<~SQL.squish, name: :branch_membership_roles_scope
      scope_type = 2 AND tenant_key IN (0, company_id)
    SQL
    table.check_constraint <<~SQL.squish, name: :branch_membership_roles_status
      status BETWEEN 0 AND 2 AND ((status = 2) = (revoked_at IS NOT NULL))
    SQL
  end

  def tenant(table)
    table.bigint :branch_id, :branch_membership_id, null: false
    table.foreign_key :branches, column: %i[company_id branch_id], primary_key: %i[company_id id]
    table.foreign_key :branch_memberships, column: %i[company_id branch_id branch_membership_id],
                                           primary_key: %i[company_id branch_id id]
    table.index %i[company_id branch_id branch_membership_id]
    table.index %i[branch_id status], where: 'deleted_at IS NULL'
    table.references :company, foreign_key: true, null: false, index: false
    table.index %i[company_id role_id]
  end

  def history(table)
    table.datetime :granted_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }
    table.datetime :starts_at, :ends_at
    table.check_constraint <<~SQL.squish, name: :branch_membership_roles_period
      ends_at > starts_at
    SQL
    table.references :granted_by, foreign_key: { to_table: :users }
    table.index %i[branch_membership_id role_id], unique: true
    table.index %i[branch_membership_id status], where: 'deleted_at IS NULL'
    table.index %i[role_id status], where: 'deleted_at IS NULL'
    table.index :ends_at, where: 'status = 1 AND ends_at IS NOT NULL AND deleted_at IS NULL'
  end

  def revocation(table)
    table.references :revoked_by, foreign_key: { to_table: :users }
    table.datetime :revoked_at
    table.string :revocation_reason, limit: 500
    table.datetime :deleted_at, index: { where: 'deleted_at IS NOT NULL' }
    table.check_constraint <<~SQL.squish, name: :branch_membership_roles_revocation
      (revoked_at IS NULL AND revoked_by_id IS NULL AND revocation_reason IS NULL) OR
      (revoked_at >= granted_at AND revoked_at IS NOT NULL AND revoked_by_id IS NOT NULL
      AND NULLIF(btrim(revocation_reason), '') IS NOT NULL)
    SQL
  end
end
