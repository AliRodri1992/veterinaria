class CreatePhones < ActiveRecord::Migration[8.1]
  def change
    create_table :phones do |table|
      columns(table)
      details(table)
      table.timestamps
      constraints(table)
      indexes(table)
    end
  end

  private

  def columns(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.references :company, null: false, foreign_key: true, index: false
    table.string :phoneable_type, limit: 100, null: false
    table.bigint :phoneable_id, null: false
    table.virtual :owner_branch_id,
                  type: :bigint,
                  as: "CASE WHEN phoneable_type = 'Branch' THEN phoneable_id END",
                  stored: true
    table.virtual :owner_contact_id,
                  type: :bigint,
                  as: "CASE WHEN phoneable_type = 'Contact' THEN phoneable_id END",
                  stored: true
    table.references :country, null: false, foreign_key: true
    table.string :number, limit: 16, null: false
    table.string :extension, limit: 15
    table.integer :phone_type, null: false, default: 0
    table.string :label, limit: 100
    table.boolean :is_primary, null: false, default: false
  end

  def details(table)
    table.boolean :has_whatsapp, null: false, default: false
    table.boolean :is_public, null: false, default: false
    table.datetime :verified_at
    table.integer :status, null: false, default: 1
    table.datetime :deleted_at
  end

  def constraints(table)
    table.index %i[phoneable_type phoneable_id]
    table.index %i[company_id phoneable_type phoneable_id]
    table.check_constraint "phoneable_type IN ('Company', 'Branch', 'Contact')", name: 'phones_owner_types'
    table.check_constraint "phoneable_type <> 'Company' OR phoneable_id = company_id", name: 'phones_company_owner'
    table.foreign_key :branches, column: %i[company_id owner_branch_id], primary_key: %i[company_id id]
    table.index %i[company_id owner_branch_id]
    table.foreign_key :contacts, column: %i[company_id owner_contact_id], primary_key: %i[company_id id]
    table.index %i[company_id owner_contact_id]
    table.check_constraint 'phone_type BETWEEN 0 AND 5', name: 'phones_phone_type_range'
    table.check_constraint 'status BETWEEN 0 AND 1', name: 'phones_status_range'
    table.index %i[company_id number]
    table.index %i[company_id phoneable_type phoneable_id number extension],
                unique: true,
                where: 'deleted_at IS NULL',
                name: 'distinct_owner_phone',
                nulls_not_distinct: true
  end

  def indexes(table)
    table.index %i[company_id phoneable_type phoneable_id],
                unique: true,
                where: 'deleted_at IS NULL AND status = 1 AND is_primary',
                name: 'one_primary_phone'
    table.check_constraint "number ~ '^[+][1-9][0-9]{1,14}$'", name: 'phones_e164_number'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
