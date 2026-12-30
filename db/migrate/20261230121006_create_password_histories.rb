class CreatePasswordHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :password_histories do |table|
      table.datetime :created_at, null: false
      history(table)
    end
  end

  private

  def history(table)
    table.references :user, null: false, foreign_key: true, index: false
    table.string :password_digest, limit: 255, null: false
    table.integer :change_reason, null: false
    table.index %i[user_id created_at id], order: { created_at: :desc, id: :desc }
    table.check_constraint 'change_reason BETWEEN 0 AND 3', name: 'history_change_reason'
    table.check_constraint "password_digest <> ''", name: 'history_digest'
  end
end
