class CreateSettlements < ActiveRecord::Migration[8.1]
  def change
    create_table :settlements do |t|
      t.references :postal_code, null: false, foreign_key: true, index: false
      t.references :city, null: false, foreign_key: true
      t.references :settlement_type, null: false, foreign_key: true
      t.string :name, null: false
      t.timestamps

      t.index %i[postal_code_id city_id settlement_type_id name], unique: true, name: 'unique_settlement_identity'
    end
  end
end
