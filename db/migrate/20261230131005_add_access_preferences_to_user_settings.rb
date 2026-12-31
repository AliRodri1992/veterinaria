class AddAccessPreferencesToUserSettings < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    columns
    indexes
    constraints
    reversible do |dir|
      dir.up do
        validate_foreign_key :user_settings, :companies, column: :preferred_company_id
        validate_foreign_key :user_settings, :branches, column: %i[preferred_company_id preferred_branch_id]
        validate_check_constraint :user_settings, name: :user_settings_context
      end
    end
  end

  private

  # Independent nullable column additions keep concurrent index creation outside a transaction.
  def columns
    add_column :user_settings, :preferred_portal, :integer
    add_column :user_settings, :preferred_company_id, :bigint
    add_column :user_settings, :preferred_branch_id, :bigint
  end

  def indexes
    add_index :user_settings, %i[preferred_company_id preferred_branch_id], algorithm: :concurrently
    add_index :user_settings, :preferred_branch_id, algorithm: :concurrently
  end

  def constraints
    add_foreign_key :user_settings, :companies, column: :preferred_company_id, validate: false
    add_foreign_key :user_settings, :branches, column: %i[preferred_company_id preferred_branch_id],
                                               primary_key: %i[company_id id], validate: false
    add_check_constraint :user_settings, <<~SQL.squish, name: :user_settings_context, validate: false
      CASE WHEN preferred_portal = 1 THEN (preferred_branch_id IS NULL OR preferred_company_id IS NOT NULL)
           ELSE (preferred_portal IS NULL OR preferred_portal IN (0, 2)) AND preferred_company_id IS NULL AND preferred_branch_id IS NULL END
    SQL
  end
end
