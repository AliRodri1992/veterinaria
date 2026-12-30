class CreateUserProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :user_profiles do |table|
      table.timestamps
      identity(table)
      constraints(table)
    end
  end

  private

  def identity(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.index :public_id, unique: true
    table.references :user, null: false, foreign_key: true, index: { unique: true }
    table.string :first_name, null: false, limit: 100
    table.string :middle_name, limit: 100
    table.string :last_name, null: false, limit: 100
    table.string :second_last_name, limit: 100
    table.string :display_name, limit: 150
    table.date :birth_date
    table.references :country, foreign_key: true
    table.text :bio
  end

  def constraints(table)
    table.index %i[last_name first_name]
    table.check_constraint "trim(first_name) <> '' AND trim(last_name) <> ''", name: 'profiles_names'
    table.check_constraint 'char_length(bio) <= 1000', name: 'profiles_bio'
  end
end
