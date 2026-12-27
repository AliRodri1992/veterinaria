class CreateUnitsOfMeasure < ActiveRecord::Migration[8.1]
  def change
    create_table :units_of_measure do |t|
      t.references :measurement_category, null: false, foreign_key: true, index: false
      t.string :code, null: false
      t.string :name, null: false
      t.string :symbol, null: false
      t.decimal :factor, null: false, precision: 30, scale: 12
      t.decimal :offset, null: false, precision: 30, scale: 12, default: 0
      t.timestamps

      t.index %i[measurement_category_id code], unique: true
      t.check_constraint 'factor > 0', name: 'units_positive_factor'
    end
  end
end
