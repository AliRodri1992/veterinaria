class CreateWaitlistEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :waitlist_entries do |t|
      t.uuid :public_id, default: -> { 'gen_random_uuid()' }, null: false, index: { unique: true }
      t.string :full_name, :clinic, null: false, limit: 150
      t.string :email, null: false, limit: 254, index: { unique: true }
      t.string :phone, limit: 25
      t.integer :branches
      t.string :plan, index: true
      t.datetime :consented_at, null: false
      t.string :notice_version, null: false
      t.string :status, null: false, default: 'registered'
      t.datetime :followed_at
      tracking(t)
      t.timestamps
      constraints(t)
    end
  end

  private

  def tracking(table)
    table.uuid :invitation
    table.integer :lock_version, default: 0, null: false
  end

  def constraints(table)
    table.index %i[status created_at]
    table.index :created_at
    table.check_constraint 'email = lower(trim(email))', name: 'waitlist_normalized_email'
    table.check_constraint 'branches > 0', name: 'waitlist_positive_branches'
    table.check_constraint "plan IN ('Básico','Profesional','Empresarial')", name: 'waitlist_plan'
    table.check_constraint <<~SQL.squish, name: 'waitlist_status'
      status IN ('registered','contacted','invited','enabled','converted','uninterested','cancelled')
    SQL
  end
end
