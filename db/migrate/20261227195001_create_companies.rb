class CreateCompanies < ActiveRecord::Migration[8.1]
  def change
    create_table :companies do |table|
      columns(table)
      details(table)
      table.timestamps
      constraints(table)
    end
  end

  private

  def columns(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.string :code, limit: 30, null: false
    table.string :name, limit: 150, null: false
    table.references :country, null: false, foreign_key: true
    table.string :website, limit: 500
    table.text :description
    table.integer :status, null: false, default: 3
    table.integer :lock_version, null: false, default: 0
    table.string :legal_name, limit: 255
    table.string :tax_identifier, limit: 50
    table.string :email, limit: 254, null: false
    table.datetime :activated_at
  end

  def details(table)
    table.datetime :suspended_at
    table.text :suspension_reason
    table.datetime :deleted_at
  end

  def constraints(table)
    table.check_constraint 'status BETWEEN 0 AND 3', name: 'companies_status_range'
    table.index :code, unique: true
    table.index %i[country_id tax_identifier],
                unique: true,
                where: 'deleted_at IS NULL',
                name: 'company_tax_identity'
    table.index :status, where: 'deleted_at IS NULL'
    table.index 'lower(email)', where: 'deleted_at IS NULL'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
