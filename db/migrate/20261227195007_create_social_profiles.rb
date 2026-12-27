class CreateSocialProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :social_profiles do |table|
      columns(table)
      details(table)
      table.timestamps
      constraints(table)
    end
  end

  private

  def columns(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.references :company, null: false, foreign_key: true, index: false
    table.string :socialable_type, limit: 100, null: false
    table.bigint :socialable_id, null: false
    table.virtual :owner_branch_id,
                  type: :bigint,
                  as: "CASE WHEN socialable_type = 'Branch' THEN socialable_id END",
                  stored: true
    table.references :social_network, null: false, foreign_key: true
    table.string :username, limit: 150
    table.string :url, limit: 2048, null: false
    table.string :label, limit: 100
    table.integer :position, null: false, default: 0
    table.boolean :is_public, null: false, default: false
    table.integer :status, null: false, default: 1
  end

  def details(table)
    table.datetime :deleted_at
  end

  def constraints(table)
    table.index %i[socialable_type socialable_id]
    table.index %i[company_id socialable_type socialable_id]
    table.check_constraint "socialable_type IN ('Company', 'Branch')", name: 'social_profiles_owner_types'
    table.check_constraint "socialable_type <> 'Company' OR socialable_id = company_id",
                           name: 'social_profiles_company_owner'
    table.foreign_key :branches, column: %i[company_id owner_branch_id], primary_key: %i[company_id id]
    table.index %i[company_id owner_branch_id]
    table.check_constraint 'status BETWEEN 0 AND 1', name: 'social_profiles_status_range'
    table.index %i[company_id socialable_type socialable_id social_network_id],
                unique: true,
                where: 'deleted_at IS NULL',
                name: 'one_profile_per_network'
    table.check_constraint 'position >= 0', name: 'social_profiles_position'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :public_id, unique: true
  end
end
