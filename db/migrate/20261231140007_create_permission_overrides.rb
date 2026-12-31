class CreatePermissionOverrides < ActiveRecord::Migration[8.1]
  def change
    create_table :permission_overrides do |table|
      table.timestamps
      table.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
      identity(table)
      tenant(table)
      limits(table)
      history(table)
      revocation(table)
    end
  end

  private

  def identity(table)
    table.references :company, foreign_key: true, index: false
    table.references :platform_membership, foreign_key: true
    table.bigint :branch_id, :company_membership_id, :branch_membership_id
    table.string :permission_key, null: false, limit: 150, index: true
    table.string :reason, null: false, limit: 500
    table.integer :effect, null: false
    table.references :granted_by, foreign_key: { to_table: :users }, null: false
  end

  def tenant(table)
    table.foreign_key :company_memberships, column: %i[company_id company_membership_id], primary_key: %i[company_id id]
    table.index %i[company_id company_membership_id]
    table.foreign_key :branches, column: %i[company_id branch_id], primary_key: %i[company_id id]
    table.foreign_key :branch_memberships, column: %i[company_id branch_id branch_membership_id],
                                           primary_key: %i[company_id branch_id id]
    table.index %i[company_id branch_id branch_membership_id]
  end

  def limits(table)
    table.check_constraint <<~SQL.squish, name: :permission_overrides_target
      num_nonnulls(platform_membership_id, company_membership_id, branch_membership_id) = 1 AND
      ((platform_membership_id IS NULL) = (company_id IS NOT NULL)) AND
      ((branch_membership_id IS NULL) = (branch_id IS NULL))
    SQL
    table.check_constraint <<~SQL.squish, name: :permission_overrides_effect
      effect IN (0, 1) AND btrim(reason) <> '' AND (effect = 0 OR ends_at IS NOT NULL)
    SQL
    table.check_constraint <<~SQL.squish, name: :permission_overrides_key
      permission_key ~ '^[a-z][a-z0-9_]*[.][a-z][a-z0-9_]*$'
    SQL
  end

  def history(table)
    table.datetime :granted_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }
    table.datetime :starts_at, :ends_at
    table.check_constraint <<~SQL.squish, name: :permission_overrides_period
      ends_at > starts_at
    SQL
    table.index :ends_at, where: 'revoked_at IS NULL'
    table.index %i[platform_membership_id permission_key], unique: true,
                                                           where: 'revoked_at IS NULL AND deleted_at IS NULL',
                                                           name: :unique_platform_override
    table.index %i[company_membership_id permission_key], unique: true,
                                                          where: 'revoked_at IS NULL AND deleted_at IS NULL',
                                                          name: :unique_company_override
    table.index %i[branch_membership_id permission_key], unique: true,
                                                         where: 'revoked_at IS NULL AND deleted_at IS NULL',
                                                         name: :unique_branch_override
  end

  def revocation(table)
    table.references :revoked_by, foreign_key: { to_table: :users }
    table.datetime :revoked_at
    table.string :revocation_reason, limit: 500
    table.datetime :deleted_at, index: { where: 'deleted_at IS NOT NULL' }
    table.check_constraint <<~SQL.squish, name: :permission_overrides_revocation
      (revoked_at IS NULL AND revoked_by_id IS NULL AND revocation_reason IS NULL) OR
      (revoked_at >= granted_at AND revoked_at IS NOT NULL AND revoked_by_id IS NOT NULL
      AND NULLIF(btrim(revocation_reason), '') IS NOT NULL)
    SQL
  end
end
