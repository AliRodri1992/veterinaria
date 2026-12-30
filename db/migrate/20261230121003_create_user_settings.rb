class CreateUserSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :user_settings do |table|
      table.timestamps
      preferences(table)
      switches(table)
      constraints(table)
    end
  end

  private

  def preferences(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.index :public_id, unique: true
    table.references :user, null: false, foreign_key: true, index: { unique: true }
    table.references :language, foreign_key: true
    table.references :time_zone, foreign_key: true
    table.string :date_format, limit: 30
    table.integer :time_format
    table.integer :first_day_of_week
    table.integer :theme, default: 0, null: false
    table.boolean :sidebar_collapsed, default: false, null: false
    table.integer :density, default: 0, null: false
    table.integer :font_size, default: 1, null: false
    table.integer :records_per_page, default: 25, null: false
  end

  def switches(table)
    table.boolean :reduce_motion, null: false, default: false
    table.boolean :high_contrast, null: false, default: false
    table.boolean :enable_email_notifications, null: false, default: true
    table.boolean :enable_push_notifications, null: false, default: false
    table.boolean :enable_sms_notifications, null: false, default: false
    table.boolean :enable_whatsapp_notifications, null: false, default: false
    table.boolean :enable_sound_notifications, null: false, default: false
  end

  def constraints(table)
    table.check_constraint 'theme BETWEEN 0 AND 2', name: 'settings_theme'
    table.check_constraint 'density BETWEEN 0 AND 2', name: 'settings_density'
    table.check_constraint 'font_size BETWEEN 0 AND 3', name: 'settings_font'
    table.check_constraint 'records_per_page IN (10,25,50,100)', name: 'settings_page_size'
    table.check_constraint 'time_format IN (0,1)', name: 'settings_time_format'
    table.check_constraint 'first_day_of_week BETWEEN 1 AND 7', name: 'settings_week'
    table.check_constraint "date_format IN ('dd/mm/yyyy','mm/dd/yyyy','yyyy-mm-dd')", name: 'settings_date_format'
  end
end
