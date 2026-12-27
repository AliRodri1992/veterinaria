class CreateCountries < ActiveRecord::Migration[8.1]
  def change
    create_table :countries do |t|
      t.references :language, null: false, foreign_key: true
      t.references :currency, null: false, foreign_key: true
      t.string :code, null: false
      t.string :alpha3, null: false
      t.string :name, null: false
      t.string :calling_code, null: false
      t.timestamps

      t.index :code, unique: true
      t.index :alpha3, unique: true
    end
  end
end
