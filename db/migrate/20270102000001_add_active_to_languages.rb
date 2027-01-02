class AddActiveToLanguages < ActiveRecord::Migration[8.1]
  def up
    add_column :languages, :active, :boolean, default: false, null: false
    # The unique code index bounds this backfill to two rows.
    safety_assured { execute "UPDATE languages SET active = TRUE WHERE code IN ('es-MX', 'en')" }
  end

  def down
    remove_column :languages, :active
  end
end
