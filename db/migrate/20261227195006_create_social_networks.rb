class CreateSocialNetworks < ActiveRecord::Migration[8.1]
  def change
    create_table :social_networks do |table|
      columns(table)
      table.timestamps
      constraints(table)
    end
  end

  private

  def columns(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.string :code, limit: 50, null: false
    table.string :name, limit: 100, null: false
    table.string :icon, limit: 100
    table.string :base_url, limit: 500
    table.integer :position, null: false, default: 0
    table.integer :status, null: false, default: 1
    table.datetime :deleted_at
  end

  def constraints(table)
    table.check_constraint 'status BETWEEN 0 AND 1', name: 'social_networks_status_range'
    table.index :code, unique: true
    table.index %i[status position]
    table.check_constraint 'position >= 0', name: 'social_networks_position'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
