class CreateCompanyMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :company_memberships do |table|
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
    table.references :user, null: false, foreign_key: true, index: false
    table.references :company, null: false, foreign_key: true, index: false
    table.datetime :starts_at, :ends_at
    table.check_constraint 'ends_at > starts_at', name: :company_memberships_period
  end

  def access(table)
    table.index %i[ends_at], where: 'deleted_at IS NULL AND status = 1 AND ends_at IS NOT NULL'
    table.integer :membership_type, null: false, default: 1
    table.index %i[company_id user_id], unique: true
    table.index %i[company_id id], unique: true
    table.check_constraint 'membership_type IN (0, 1)', name: :company_memberships_type
    table.check_constraint 'membership_type <> 0 OR ends_at IS NULL', name: :company_memberships_owner
    table.index %i[user_id status], where: 'deleted_at IS NULL'
    table.index %i[company_id status], where: 'deleted_at IS NULL'
    table.index %i[company_id membership_type], where: 'deleted_at IS NULL'
  end

  def lifecycle(table)
    table.index %i[deleted_at], where: 'deleted_at IS NOT NULL'
    table.references :granted_by, foreign_key: { to_table: :users }
    table.references :suspended_by, foreign_key: { to_table: :users }
    table.references :revoked_by, foreign_key: { to_table: :users }
    table.check_constraint 'status BETWEEN 0 AND 3', name: :company_memberships_status
    table.check_constraint 'status <> 1 OR activated_at IS NOT NULL', name: :company_memberships_activation
    table.check_constraint 'status <> 2 OR (suspended_at IS NOT NULL AND ' \
                           "btrim(coalesce(suspension_reason, '')) <> '')",
                           name: :company_memberships_suspension
    table.datetime :revoked_at
  end

  def constraints(table)
    table.string :revocation_reason, limit: 500
    table.check_constraint 'status <> 3 OR (revoked_at IS NOT NULL AND ' \
                           "btrim(coalesce(revocation_reason, '')) <> '')",
                           name: :company_memberships_revocation
  end
end
