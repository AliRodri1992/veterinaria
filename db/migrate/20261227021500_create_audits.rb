class CreateAudits < ActiveRecord::Migration[8.1]
  def change
    create_table :audits do |t|
      t.references :auditable, polymorphic: true, null: false, index: false
      t.references :associated, polymorphic: true
      t.references :user, polymorphic: true
      t.string :username
      t.string :action, null: false
      t.jsonb :audited_changes, null: false
      t.integer :version, default: 0, null: false
      t.text :comment
      t.string :remote_address, :request_uuid
      t.datetime :created_at, null: false

      t.index %i[auditable_type auditable_id version], name: 'auditable_index'
      t.index :request_uuid
      t.index :created_at
    end
  end
end
