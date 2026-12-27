class CreateCompanySettings < ActiveRecord::Migration[8.1]
  def change
    create_table :company_settings do |table|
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
    table.references :time_zone, null: false, foreign_key: true
    table.references :language, null: false, foreign_key: true
    table.references :currency, null: false, foreign_key: true
    table.references :weight_unit, null: false, foreign_key: { to_table: :units_of_measure }
    table.references :temperature_unit, null: false, foreign_key: { to_table: :units_of_measure }
    table.references :length_unit, null: false, foreign_key: { to_table: :units_of_measure }
    table.string :date_format, limit: 30, null: false, default: 'dd/mm/yyyy'
    table.string :decimal_separator, limit: 1, null: false, default: '.'
    table.string :thousands_separator, limit: 1, null: false, default: ','
    table.integer :time_format, null: false, default: 1
  end

  def details(table)
    table.integer :first_day_of_week, null: false, default: 1
    table.integer :appointment_duration, null: false, default: 30
    table.integer :appointment_interval, null: false, default: 15
    table.integer :booking_advance_days, null: false, default: 30
    table.integer :minimum_booking_notice, null: false, default: 60
    table.integer :cancellation_notice_hours, null: false, default: 24
    table.boolean :allow_online_booking, null: false, default: false
    table.boolean :allow_overbooking, null: false, default: false
    table.boolean :enable_email_notifications, null: false, default: true
    table.boolean :enable_whatsapp_notifications, null: false, default: false
    table.boolean :enable_sms_notifications, null: false, default: false
    table.integer :lock_version, null: false, default: 0
  end

  def constraints(table)
    table.index :company_id, unique: true
    table.check_constraint 'first_day_of_week BETWEEN 1 AND 7', name: 'company_settings_week'
    table.check_constraint 'time_format IN (0, 1)', name: 'company_settings_time'
    table.check_constraint 'decimal_separator <> thousands_separator', name: 'company_settings_separators'
    table.check_constraint 'appointment_duration > 0 AND appointment_interval > 0', name: 'company_settings_duration'
    table.check_constraint 'booking_advance_days >= 0 AND minimum_booking_notice >= 0 AND ' \
                           'cancellation_notice_hours >= 0',
                           name: 'company_settings_notice'
    table.index :public_id, unique: true
  end
end
