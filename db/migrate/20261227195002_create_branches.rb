class CreateBranches < ActiveRecord::Migration[8.1]
  def change
    create_table :branches do |table|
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
    table.string :code, limit: 30, null: false
    table.string :name, limit: 150, null: false
    table.references :country, null: false, foreign_key: true
    table.string :website, limit: 500
    table.text :description
    table.integer :status, null: false, default: 3
    table.integer :lock_version, null: false, default: 0
    table.string :email, limit: 254
    table.integer :branch_type, null: false, default: 0
    table.references :time_zone, null: false, foreign_key: true
  end

  def details(table)
    table.boolean :is_headquarters, null: false, default: false
    table.boolean :provides_emergency_service, null: false, default: false
    table.boolean :emergency_24_hours, null: false, default: false
    table.boolean :is_public, null: false, default: false
    table.date :opened_on
    table.date :closed_on
    table.datetime :deleted_at
  end

  def constraints(table)
    table.check_constraint 'status BETWEEN 0 AND 3', name: 'branches_status_range'
    table.check_constraint 'branch_type BETWEEN 0 AND 7', name: 'branches_branch_type_range'
    table.index %i[company_id id], unique: true
    table.index %i[company_id code], unique: true, where: 'deleted_at IS NULL'
    table.index %i[company_id status], where: 'deleted_at IS NULL'
    table.index :company_id,
                unique: true,
                where: 'deleted_at IS NULL AND status = 1 AND is_headquarters',
                name: 'one_active_headquarters'
    table.index %i[country_id is_public],
                where: 'deleted_at IS NULL AND status = 1 AND is_public',
                name: 'public_branches'
    table.check_constraint 'NOT emergency_24_hours OR provides_emergency_service', name: 'branches_emergency_service'
    table.check_constraint 'closed_on >= opened_on', name: 'branches_dates'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
