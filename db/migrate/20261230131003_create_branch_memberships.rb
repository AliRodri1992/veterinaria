class CreateBranchMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :branch_memberships do |table|
      table.timestamps
      identity(table)
      access(table)
      lifecycle(table)
      constraints(table)
    end
  end

  private

  def identity(table)
    table.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
    table.integer :status, null: false, default: 0
    table.datetime :activated_at, :suspended_at, :deleted_at
    table.string :suspension_reason, limit: 500
    table.references :company, null: false, foreign_key: true, index: false
    table.datetime :starts_at, :ends_at
    table.check_constraint 'ends_at > starts_at', name: :branch_memberships_period
    table.index %i[ends_at], where: 'deleted_at IS NULL AND status = 1 AND ends_at IS NOT NULL'
  end

  def access(table)
    table.bigint :company_membership_id, :branch_id, null: false
    table.index %i[company_membership_id branch_id], unique: true
    table.index %i[company_id branch_id]
    table.foreign_key :branches, column: %i[company_id branch_id], primary_key: %i[company_id id]
    table.index %i[branch_id status], where: 'deleted_at IS NULL'
    table.index %i[company_id company_membership_id]
    table.foreign_key :company_memberships, column: %i[company_id company_membership_id], primary_key: %i[company_id id]
    table.index %i[company_membership_id status], where: 'deleted_at IS NULL'
    table.index %i[deleted_at], where: 'deleted_at IS NOT NULL'
  end

  def lifecycle(table)
    table.references :granted_by, foreign_key: { to_table: :users }
    table.references :suspended_by, foreign_key: { to_table: :users }
    table.references :revoked_by, foreign_key: { to_table: :users }
    table.check_constraint 'status BETWEEN 0 AND 3', name: :branch_memberships_status
    table.check_constraint 'status <> 1 OR activated_at IS NOT NULL', name: :branch_memberships_activation
    table.check_constraint 'status <> 2 OR (suspended_at IS NOT NULL AND ' \
                           "btrim(coalesce(suspension_reason, '')) <> '')",
                           name: :branch_memberships_suspension
    table.datetime :revoked_at
    table.string :revocation_reason, limit: 500
  end

  def constraints(table)
    table.check_constraint 'status <> 3 OR (revoked_at IS NOT NULL AND ' \
                           "btrim(coalesce(revocation_reason, '')) <> '')",
                           name: :branch_memberships_revocation
  end
end
