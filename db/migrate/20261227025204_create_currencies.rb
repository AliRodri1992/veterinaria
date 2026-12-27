class CreateCurrencies < ActiveRecord::Migration[8.1]
  def change
    create_table :currencies do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.string :symbol, null: false
      t.integer :decimal_places, null: false
      t.timestamps

      t.index :code, unique: true
      t.check_constraint 'decimal_places BETWEEN 0 AND 6', name: 'currencies_decimal_places_range'
    end
  end
end
