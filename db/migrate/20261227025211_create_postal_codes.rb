class CreatePostalCodes < ActiveRecord::Migration[8.1]
  def change
    create_table :postal_codes do |t|
      t.references :country, null: false, foreign_key: true, index: false
      t.string :code, null: false
      t.timestamps

      t.index %i[country_id code], unique: true
    end
  end
end
