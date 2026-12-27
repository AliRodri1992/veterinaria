class CreateSpecialClosures < ActiveRecord::Migration[8.1]
  def change
    create_table :special_closures do |table|
      columns(table)
      details(table)
      table.timestamps
      constraints(table)
    end
  end

  private

  def columns(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.references :company, null: false, foreign_key: true, index: false
    table.references :branch, null: false, foreign_key: true
    table.string :title, limit: 150, null: false
    table.text :reason, null: false
    table.integer :closure_type, null: false, default: 0
    table.integer :service_type
    table.datetime :starts_at, null: false
    table.datetime :ends_at
    table.boolean :affects_emergencies, null: false, default: false
    table.boolean :is_public, null: false, default: false
    table.text :public_message
  end

  def details(table)
    table.datetime :cancelled_at
    table.text :cancellation_reason
    table.datetime :deleted_at
  end

  def constraints(table)
    table.index %i[company_id branch_id]
    table.foreign_key :branches, column: %i[company_id branch_id], primary_key: %i[company_id id]
    table.check_constraint 'closure_type BETWEEN 0 AND 7', name: 'special_closures_closure_type_range'
    table.check_constraint 'service_type BETWEEN 0 AND 4', name: 'special_closures_service'
    table.check_constraint 'ends_at > starts_at', name: 'special_closures_interval'
    table.check_constraint 'NOT is_public OR public_message IS NOT NULL', name: 'special_closures_message'
    table.check_constraint 'service_type <> 1 OR affects_emergencies', name: 'special_closures_emergency'
    table.index %i[branch_id starts_at], where: 'deleted_at IS NULL AND cancelled_at IS NULL'
    table.index %i[branch_id ends_at], where: 'deleted_at IS NULL AND cancelled_at IS NULL'
    table.index %i[branch_id service_type starts_at], where: 'deleted_at IS NULL AND cancelled_at IS NULL'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
