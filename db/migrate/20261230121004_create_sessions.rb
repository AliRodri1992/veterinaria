class CreateSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :sessions do |table|
      table.timestamps
      identity(table)
      lifetime(table)
      indexes(table)
      constraints(table)
    end
  end

  private

  def identity(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.index :public_id, unique: true
    table.references :user, null: false, foreign_key: true
    table.string :token_digest, null: false, limit: 64
    table.inet :ip_address
    table.string :user_agent, limit: 512
    table.string :device_name, limit: 150
    table.integer :device_type, null: false, default: 0
    table.string :browser, limit: 100
    table.string :operating_system, limit: 100
    table.boolean :remember_me, null: false, default: false
  end

  def lifetime(table)
    table.datetime :authenticated_at, null: false
    table.datetime :last_activity_at, null: false
    table.datetime :expires_at, null: false
    table.datetime :idle_expires_at, null: false
    table.datetime :revoked_at
    table.integer :revocation_reason
    table.references :revoked_by, foreign_key: { to_table: :users }
  end

  def indexes(table)
    table.index :token_digest, unique: true
    table.index %i[user_id last_activity_at], where: 'revoked_at IS NULL'
    table.index :expires_at, where: 'revoked_at IS NULL'
    table.index :idle_expires_at, where: 'revoked_at IS NULL'
    table.index :revoked_at, where: 'revoked_at IS NOT NULL'
  end

  def constraints(table)
    table.check_constraint 'device_type BETWEEN 0 AND 4', name: 'sessions_device'
    table.check_constraint 'revocation_reason BETWEEN 0 AND 9', name: 'sessions_reason'
    table.check_constraint '(revoked_at IS NULL) = (revocation_reason IS NULL)', name: 'sessions_revocation'
    table.check_constraint 'authenticated_at <= last_activity_at AND last_activity_at < idle_expires_at',
                           name: 'sessions_activity'
    table.check_constraint 'idle_expires_at <= expires_at', name: 'sessions_expiration'
    table.check_constraint "token_digest ~ '^[0-9a-f]{64}$'", name: 'sessions_token'
  end
end
