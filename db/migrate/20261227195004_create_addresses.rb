class CreateAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :addresses do |table|
      columns(table)
      details(table)
      metadata(table)
      table.timestamps
      constraints(table)
      indexes(table)
    end
  end

  private

  def columns(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.references :company, null: false, foreign_key: true, index: false
    table.string :addressable_type, limit: 100, null: false
    table.bigint :addressable_id, null: false
    table.virtual :owner_branch_id,
                  type: :bigint,
                  as: "CASE WHEN addressable_type = 'Branch' THEN addressable_id END",
                  stored: true
    table.virtual :owner_contact_id,
                  type: :bigint,
                  as: "CASE WHEN addressable_type = 'Contact' THEN addressable_id END",
                  stored: true
    table.integer :address_type, null: false, default: 0
    table.string :label, limit: 100
    table.references :country, null: false, foreign_key: true
    table.references :administrative_division, foreign_key: true
    table.references :municipality, foreign_key: { to_table: :administrative_divisions }
    table.references :city, foreign_key: true
  end

  def details(table)
    table.references :postal_code, foreign_key: true
    table.references :settlement, foreign_key: true
    table.string :street, limit: 200, null: false
    table.string :external_number, limit: 30
    table.string :internal_number, limit: 30
    table.string 'address_line_2', limit: 200
    table.string :postal_code_text, limit: 20
    table.string :city_text, limit: 150
    table.string :division_text, limit: 150
    table.string :municipality_text, limit: 150
    table.string :settlement_text, limit: 150
    table.text :references
  end

  def metadata(table)
    table.decimal :latitude, precision: 9, scale: 6
    table.decimal :longitude, precision: 9, scale: 6
    table.boolean :is_primary, null: false, default: false
    table.datetime :verified_at
    table.datetime :deleted_at
  end

  def constraints(table)
    table.index %i[addressable_type addressable_id]
    table.index %i[company_id addressable_type addressable_id]
    table.check_constraint "addressable_type IN ('Company', 'Branch', 'Contact')", name: 'addresses_owner_types'
    table.check_constraint "addressable_type <> 'Company' OR addressable_id = company_id",
                           name: 'addresses_company_owner'
    table.foreign_key :branches, column: %i[company_id owner_branch_id], primary_key: %i[company_id id]
    table.index %i[company_id owner_branch_id]
    table.foreign_key :contacts, column: %i[company_id owner_contact_id], primary_key: %i[company_id id]
    table.index %i[company_id owner_contact_id]
    table.check_constraint 'address_type BETWEEN 0 AND 5', name: 'addresses_address_type_range'
    table.index %i[company_id addressable_type addressable_id address_type],
                unique: true,
                where: 'deleted_at IS NULL AND is_primary',
                name: 'one_primary_address'
    table.check_constraint '(latitude IS NULL) = (longitude IS NULL)', name: 'addresses_coordinate_pair'
    table.check_constraint 'latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180',
                           name: 'addresses_coordinates'
  end

  def indexes(table)
    table.check_constraint 'city_id IS NULL OR city_text IS NULL', name: 'addresses_city_source'
    table.check_constraint 'administrative_division_id IS NULL OR division_text IS NULL',
                           name: 'addresses_division_source'
    table.check_constraint 'settlement_id IS NULL OR settlement_text IS NULL', name: 'addresses_settlement_source'
    table.check_constraint 'municipality_id IS NULL OR municipality_text IS NULL', name: 'addresses_municipality_source'
    table.check_constraint 'postal_code_id IS NULL OR postal_code_text IS NULL', name: 'addresses_postal_code_source'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
