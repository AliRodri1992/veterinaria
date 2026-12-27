class CreateCities < ActiveRecord::Migration[8.1]
  def change
    create_table :cities do |t|
      t.references :administrative_division, null: false, foreign_key: true, index: false
      t.references :time_zone, null: false, foreign_key: true
      t.string :name, null: false
      t.timestamps

      t.index %i[administrative_division_id name], unique: true
    end
  end
end
