class CreateLoginAttempts < ActiveRecord::Migration[8.1]
  def change
    create_table :login_attempts do |table|
      table.datetime :created_at, null: false
      event(table)
      indexes(table)
      constraints(table)
    end
  end

  private

  def event(table)
    table.references :user, foreign_key: true, index: false
    table.references :session, foreign_key: { on_delete: :nullify }, index: false
    table.string :identifier_digest, limit: 64, null: false
    table.inet :ip_address
    table.string :user_agent, limit: 512
    table.integer :authentication_method, default: 0, null: false
    table.integer :result, null: false
    table.integer :failure_reason
    table.string :request_id, limit: 64
  end

  def indexes(table)
    table.index %i[user_id created_at]
    table.index %i[identifier_digest created_at]
    table.index %i[ip_address created_at]
    table.index %i[result created_at]
    table.index :session_id, unique: true, where: 'session_id IS NOT NULL'
    table.index :created_at
    table.index :request_id
  end

  def constraints(table)
    table.check_constraint 'authentication_method = 0', name: 'attempts_method'
    table.check_constraint 'result BETWEEN 0 AND 3', name: 'attempts_result'
    table.check_constraint 'failure_reason BETWEEN 0 AND 8', name: 'attempts_reason'
    table.check_constraint '(result = 1) = (failure_reason IS NULL)', name: 'attempts_outcome'
    table.check_constraint 'result = 1 OR session_id IS NULL', name: 'attempts_failed_session'
    table.check_constraint 'result <> 1 OR user_id IS NOT NULL', name: 'attempts_success_user'
    table.check_constraint "identifier_digest ~ '^[0-9a-f]{64}$'", name: 'attempts_identifier'
  end
end
