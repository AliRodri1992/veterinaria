class CreateBusinessHours < ActiveRecord::Migration[8.1]
  def change
    create_table :business_hours do |table|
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
    table.references :branch, null: false, foreign_key: true, index: false
    table.integer :day_of_week, null: false
    table.integer :service_type, null: false, default: 0
    table.time :opens_at, null: false
    table.time :closes_at, null: false
    table.boolean :ends_next_day, null: false, default: false
    table.date :effective_from, null: false
    table.date :effective_until
    table.integer :status, null: false, default: 1
    table.text :notes
  end

  def details(table)
    table.datetime :deleted_at
  end

  def constraints(table)
    table.index %i[company_id branch_id]
    table.foreign_key :branches, column: %i[company_id branch_id], primary_key: %i[company_id id]
    table.check_constraint 'service_type BETWEEN 0 AND 4', name: 'business_hours_service_type_range'
    table.check_constraint 'status BETWEEN 0 AND 1', name: 'business_hours_status_range'
    table.index %i[branch_id day_of_week service_type opens_at effective_from],
                unique: true,
                where: 'deleted_at IS NULL AND status = 1',
                name: 'unique_business_opening'
    table.index %i[branch_id effective_from effective_until]
    table.check_constraint 'day_of_week BETWEEN 1 AND 7', name: 'business_hours_weekday'
    table.check_constraint 'effective_until >= effective_from', name: 'business_hours_dates'
    table.check_constraint 'ends_next_day = (closes_at <= opens_at)', name: 'business_hours_interval'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
