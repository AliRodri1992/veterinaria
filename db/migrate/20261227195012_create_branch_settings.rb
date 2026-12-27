class CreateBranchSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :branch_settings do |table|
      columns(table)
      details(table)
      table.integer :lock_version, null: false, default: 0
      table.timestamps
      constraints(table)
    end
  end

  private

  def columns(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.references :company, null: false, foreign_key: true, index: false
    table.references :branch, null: false, foreign_key: true, index: false
    table.boolean :inherit_social_profiles, null: false, default: true
    table.references :language, foreign_key: true
    table.references :currency, foreign_key: true
    table.references :weight_unit, foreign_key: { to_table: :units_of_measure }
    table.references :temperature_unit, foreign_key: { to_table: :units_of_measure }
    table.references :length_unit, foreign_key: { to_table: :units_of_measure }
    table.string :date_format, limit: 30
    table.string :decimal_separator, limit: 1
    table.string :thousands_separator, limit: 1
  end

  def details(table)
    table.integer :time_format
    table.integer :first_day_of_week
    table.integer :appointment_duration
    table.integer :appointment_interval
    table.integer :booking_advance_days
    table.integer :minimum_booking_notice
    table.integer :cancellation_notice_hours
    # NULL inherits the company preference. False is an explicit override.
    table.boolean :allow_online_booking
    table.boolean :allow_overbooking
    table.boolean :enable_email_notifications
    table.boolean :enable_whatsapp_notifications
    table.boolean :enable_sms_notifications
  end

  def constraints(table)
    table.index %i[company_id branch_id]
    table.foreign_key :branches, column: %i[company_id branch_id], primary_key: %i[company_id id]
    table.index :branch_id, unique: true, name: 'unique_branch_settings'
    table.check_constraint 'first_day_of_week BETWEEN 1 AND 7', name: 'branch_settings_week'
    table.check_constraint 'time_format IN (0, 1)', name: 'branch_settings_time'
    table.check_constraint 'decimal_separator <> thousands_separator', name: 'branch_settings_separators'
    table.check_constraint 'appointment_duration > 0 AND appointment_interval > 0', name: 'branch_settings_duration'
    table.check_constraint 'booking_advance_days >= 0 AND minimum_booking_notice >= 0 AND ' \
                           'cancellation_notice_hours >= 0',
                           name: 'branch_settings_notice'
    table.index :public_id, unique: true
  end
end
