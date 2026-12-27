class CreateHolidays < ActiveRecord::Migration[8.1]
  def change
    create_table :holidays do |table|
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
    table.references :branch, foreign_key: true
    table.string :name, limit: 150, null: false
    table.date :holiday_date, null: false
    table.integer :holiday_type, null: false, default: 0
    table.integer :service_type, null: false, default: 0
    table.boolean :is_closed, null: false, default: true
    table.time :opens_at
    table.time :closes_at
    table.text :notes
    table.integer :status, null: false, default: 1
  end

  def details(table)
    table.datetime :deleted_at
  end

  def constraints(table)
    table.index %i[company_id branch_id]
    table.foreign_key :branches, column: %i[company_id branch_id], primary_key: %i[company_id id]
    table.check_constraint 'holiday_type BETWEEN 0 AND 4', name: 'holidays_holiday_type_range'
    table.check_constraint 'service_type BETWEEN 0 AND 4', name: 'holidays_service_type_range'
    table.check_constraint 'status BETWEEN 0 AND 1', name: 'holidays_status_range'
    table.index %i[company_id branch_id holiday_date service_type],
                unique: true,
                where: 'deleted_at IS NULL',
                name: 'one_holiday_per_scope',
                nulls_not_distinct: true
    table.check_constraint '(is_closed AND opens_at IS NULL AND closes_at IS NULL) OR ' \
                           '(NOT is_closed AND opens_at IS NOT NULL AND closes_at IS NOT NULL ' \
                           'AND opens_at < closes_at)',
                           name: 'holidays_hours'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
