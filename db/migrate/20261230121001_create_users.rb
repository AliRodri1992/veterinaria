class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |table|
      table.timestamps
      identity(table)
      activity(table)
      constraints(table)
      indexes(table)
    end
  end

  private

  def identity(table)
    table.uuid :public_id, null: false, default: -> { 'gen_random_uuid()' }
    table.index :public_id, unique: true
    table.string :email, null: false, limit: 254
    table.string :password_digest, null: false, limit: 255
    table.integer :status, null: false, default: 0
    table.datetime :email_verified_at
    table.datetime :verification_sent_at
    table.integer :verification_version, null: false, default: 0
    table.string :pending_email, limit: 254
    table.datetime :password_changed_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }
    table.datetime :password_reset_sent_at
    table.integer :password_reset_version, null: false, default: 0
  end

  def activity(table)
    table.integer :failed_login_attempts, null: false, default: 0
    table.datetime :failed_login_window_started_at
    table.datetime :last_failed_login_at
    table.datetime :locked_until
    table.datetime :last_login_at
    table.datetime :activated_at
    table.datetime :suspended_at
    table.text :suspension_reason
    table.datetime :deleted_at
  end

  def constraints(table)
    table.check_constraint 'status BETWEEN 0 AND 3', name: 'users_status'
    table.check_constraint 'status <> 1 OR email_verified_at IS NOT NULL', name: 'users_verified'
    table.check_constraint "status <> 2 OR (suspended_at IS NOT NULL AND COALESCE(trim(suspension_reason),'') <> '')",
                           name: 'users_suspended'
    table.check_constraint "email = lower(trim(email)) AND email <> '' AND password_digest <> ''",
                           name: 'users_identity'
    table.check_constraint 'lower(pending_email) <> email', name: 'users_pending_email'
    table.check_constraint 'verification_version >= 0 AND password_reset_version >= 0 AND failed_login_attempts >= 0',
                           name: 'users_counters'
  end

  def indexes(table)
    table.index 'lower(email)', unique: true, name: 'unique_user_email'
    table.index :status, where: 'deleted_at IS NULL'
    table.index :locked_until, where: 'locked_until IS NOT NULL'
    table.index :last_login_at, where: 'deleted_at IS NULL'
    table.index :deleted_at, where: 'deleted_at IS NOT NULL'
    table.index :verification_sent_at, where: 'status = 0 AND deleted_at IS NULL'
  end
end
