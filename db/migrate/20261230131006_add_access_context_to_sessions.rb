class AddAccessContextToSessions < ActiveRecord::Migration[8.1]
  disable_ddl_transaction!

  def change
    columns
    indexes
    constraints
    reversible do |dir|
      dir.up do
        validate_foreign_key :sessions, :companies, column: :current_company_id
        validate_foreign_key :sessions, :branches, column: %i[current_company_id current_branch_id]
        validate_check_constraint :sessions, name: :sessions_context
      end
    end
  end

  private

  # Independent nullable column additions keep concurrent index creation outside a transaction.
  def columns
    add_column :sessions, :current_portal, :integer
    add_column :sessions, :current_company_id, :bigint
    add_column :sessions, :current_branch_id, :bigint
    add_column :sessions, :context_changed_at, :datetime
  end

  def indexes
    add_index :sessions, %i[current_company_id current_branch_id], algorithm: :concurrently
    add_index :sessions, :current_branch_id, algorithm: :concurrently
    add_index :sessions, %i[user_id current_portal], where: 'revoked_at IS NULL', algorithm: :concurrently
    add_index :sessions, %i[current_company_id user_id], where: 'revoked_at IS NULL', algorithm: :concurrently
    add_index :sessions, %i[current_branch_id user_id], where: 'revoked_at IS NULL', algorithm: :concurrently
  end

  def constraints
    add_foreign_key :sessions, :companies, column: :current_company_id, validate: false
    add_foreign_key :sessions, :branches, column: %i[current_company_id current_branch_id],
                                          primary_key: %i[company_id id], validate: false
    add_check_constraint :sessions, <<~SQL.squish, name: :sessions_context, validate: false
      CASE WHEN current_portal = 1 THEN (current_company_id IS NOT NULL AND current_branch_id IS NOT NULL)
           ELSE (current_portal IS NULL OR current_portal IN (0, 2)) AND current_company_id IS NULL AND current_branch_id IS NULL END
    SQL
  end
end
