class CreateTimeZones < ActiveRecord::Migration[8.1]
  def change
    create_table :time_zones do |t|
      t.string :identifier, null: false
      t.timestamps

      t.index :identifier, unique: true
    end
  end
end
