class CreateAdministrativeDivisions < ActiveRecord::Migration[8.1]
  def change
    create_table :administrative_divisions do |t|
      t.references :country, null: false, foreign_key: true, index: false
      t.references :parent, foreign_key: { to_table: :administrative_divisions }
      t.string :code, null: false
      t.string :name, null: false
      t.string :kind, null: false
      t.timestamps

      t.index %i[country_id code], unique: true
      t.check_constraint 'parent_id <> id', name: 'divisions_no_self_parent'
    end
  end
end
