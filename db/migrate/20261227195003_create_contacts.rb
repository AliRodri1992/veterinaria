class CreateContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :contacts do |table|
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
    table.string :contactable_type, limit: 100, null: false
    table.bigint :contactable_id, null: false
    table.virtual :owner_branch_id,
                  type: :bigint,
                  as: "CASE WHEN contactable_type = 'Branch' THEN contactable_id END",
                  stored: true
    table.string :first_name, limit: 100, null: false
    table.string :middle_name, limit: 100
    table.string :last_name, limit: 100, null: false
    table.string :second_last_name, limit: 100
    table.string :email, limit: 254
    table.string :job_title, limit: 150
    table.string :department, limit: 150
  end

  def details(table)
    table.integer :contact_type, null: false, default: 0
    table.boolean :is_primary, null: false, default: false
    table.text :notes
    table.integer :status, null: false, default: 1
    table.datetime :deleted_at
  end

  def constraints(table)
    table.index %i[contactable_type contactable_id]
    table.index %i[company_id contactable_type contactable_id]
    table.check_constraint "contactable_type IN ('Company', 'Branch')", name: 'contacts_owner_types'
    table.check_constraint "contactable_type <> 'Company' OR contactable_id = company_id",
                           name: 'contacts_company_owner'
    table.foreign_key :branches, column: %i[company_id owner_branch_id], primary_key: %i[company_id id]
    table.index %i[company_id owner_branch_id]
    table.check_constraint 'contact_type BETWEEN 0 AND 8', name: 'contacts_contact_type_range'
    table.check_constraint 'status BETWEEN 0 AND 1', name: 'contacts_status_range'
    table.index %i[company_id id], unique: true
    table.index 'company_id, lower(email)', name: 'contact_email'
    table.index %i[company_id contactable_type contactable_id contact_type],
                unique: true,
                where: 'deleted_at IS NULL AND status = 1 AND is_primary',
                name: 'one_primary_contact'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
  end

  def indexes(table)
    table.index :public_id, unique: true
  end
end
