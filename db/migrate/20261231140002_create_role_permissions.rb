class CreateRolePermissions < ActiveRecord::Migration[8.1]
  def change
    create_table :role_permissions do |table|
      table.timestamps
      table.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
      grant(table)
    end
  end

  private

  def grant(table)
    table.references :role, null: false, foreign_key: true, index: false
    table.references :granted_by, foreign_key: { to_table: :users }
    table.string :permission_key, limit: 150, null: false
    table.index %i[role_id permission_key], unique: true
    table.index %i[permission_key role_id]
    table.check_constraint <<~SQL.squish, name: :role_permissions_key
      permission_key ~ '^[a-z][a-z0-9_]*[.][a-z][a-z0-9_]*$'
    SQL
  end
end
