class CreateRoles < ActiveRecord::Migration[8.1]
  def change
    create_table :roles do |table|
      table.timestamps
      table.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
      identity(table)
      keys(table)
      limits(table)
    end
  end

  private

  def identity(table)
    table.references :company, foreign_key: true, index: false
    table.string :code, limit: 80, null: false
    table.string :name, limit: 100
    table.string :description, limit: 500
    table.integer :scope_type, null: false
    table.integer :status, :position, :lock_version, null: false, default: 0
    table.boolean :system_role, :protected_role, null: false, default: false
    table.datetime :deleted_at, index: { where: 'deleted_at IS NOT NULL' }
    table.references :created_by, foreign_key: { to_table: :users }
    table.references :updated_by, foreign_key: { to_table: :users }
  end

  def keys(table)
    table.virtual :tenant_key, type: :bigint, as: 'COALESCE(company_id, 0)', stored: true
    table.index %i[company_id scope_type code], unique: true, nulls_not_distinct: true
    table.index %i[id scope_type tenant_key], unique: true, name: :role_assignment_target
    table.index %i[company_id status], where: 'deleted_at IS NULL'
    table.index %i[scope_type status position], where: 'deleted_at IS NULL'
  end

  def limits(table)
    table.check_constraint <<~SQL.squish, name: :roles_state
      status IN (0, 1) AND scope_type BETWEEN 0 AND 2 AND position >= 0 AND lock_version >= 0
    SQL
    table.check_constraint <<~SQL.squish, name: :roles_code
      code ~ '^[a-z][a-z0-9]*(_[a-z0-9]+)*$'
    SQL
    table.check_constraint <<~SQL.squish, name: :roles_tenant
      (system_role AND company_id IS NULL) OR
      (NOT system_role AND NOT protected_role AND company_id IS NOT NULL AND company_id > 0
      AND scope_type IN (1, 2) AND NULLIF(btrim(name), '') IS NOT NULL)
    SQL
    table.check_constraint <<~SQL.squish, name: :roles_protected
      NOT protected_role OR (status = 1 AND deleted_at IS NULL)
    SQL
  end
end
