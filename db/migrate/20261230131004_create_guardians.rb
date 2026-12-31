class CreateGuardians < ActiveRecord::Migration[8.1]
  def change
    create_table :guardians do |table|
      table.timestamps
      identity(table)
      access(table)
    end
  end

  private

  def identity(table)
    table.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
    table.integer :status, null: false, default: 0
    table.datetime :activated_at, :suspended_at, :deleted_at
    table.string :suspension_reason, limit: 500
    table.references :user, null: false, foreign_key: true, index: { unique: true }
    table.index %i[status], where: 'deleted_at IS NULL'
    table.index %i[deleted_at], where: 'deleted_at IS NOT NULL'
    table.references :suspended_by, foreign_key: { to_table: :users }
  end

  def access(table)
    table.check_constraint 'status BETWEEN 0 AND 3', name: :guardians_status
    table.check_constraint 'status <> 1 OR activated_at IS NOT NULL', name: :guardians_activation
    table.check_constraint 'status <> 2 OR (suspended_at IS NOT NULL AND ' \
                           "btrim(coalesce(suspension_reason, '')) <> '')",
                           name: :guardians_suspension
    table.datetime :deactivated_at
    table.check_constraint 'status <> 3 OR deactivated_at IS NOT NULL', name: :guardians_inactive
  end
end
