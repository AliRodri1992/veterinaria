class CreateAudits < ActiveRecord::Migration[8.1]
  def change
    create_table :audits do |table|
      table.references :auditable, :associated, :user, polymorphic: true, index: false
      table.string :username, :action, :remote_address, :request_uuid
      table.text :comment
      table.jsonb :audited_changes
      table.integer :version, default: 0
      table.timestamps
      table.index %i[auditable_type auditable_id version]
      table.index %i[associated_type associated_id]
      table.index %i[user_type user_id]
      table.index :request_uuid
      table.index :created_at
    end
  end
end
