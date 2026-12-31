class CreatePlatformMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :platform_memberships do |table|
      table.timestamps
      identity(table)
      access(table)
      lifecycle(table)
    end
  end

  private

  def identity(table)
    table.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
    table.integer :status, null: false, default: 0
    table.datetime :activated_at, :suspended_at, :deleted_at
    table.string :suspension_reason, limit: 500
    table.references :user, null: false, foreign_key: true, index: { unique: true }
    table.index %i[status], where: 'deleted_at IS NULL'
    table.index %i[deleted_at], where: 'deleted_at IS NOT NULL'
    table.references :granted_by, foreign_key: { to_table: :users }
  end

  def access(table)
    table.references :suspended_by, foreign_key: { to_table: :users }
    table.references :revoked_by, foreign_key: { to_table: :users }
    table.check_constraint 'status BETWEEN 0 AND 3', name: :platform_memberships_status
    table.check_constraint 'status <> 1 OR activated_at IS NOT NULL', name: :platform_memberships_activation
    table.check_constraint 'status <> 2 OR (suspended_at IS NOT NULL AND ' \
                           "btrim(coalesce(suspension_reason, '')) <> '')",
                           name: :platform_memberships_suspension
    table.datetime :revoked_at
    table.string :revocation_reason, limit: 500
    table.check_constraint 'status <> 3 OR (revoked_at IS NOT NULL AND ' \
                           "btrim(coalesce(revocation_reason, '')) <> '')",
                           name: :platform_memberships_revocation
  end

  def lifecycle(table); end
end
