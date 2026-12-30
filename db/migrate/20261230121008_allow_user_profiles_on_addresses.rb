class AllowUserProfilesOnAddresses < ActiveRecord::Migration[8.1]
  # The stored column rewrites this table. Replace the constraints and unique index
  # under the same lock so no intermediate ownership state is visible.
  def change
    safety_assured { update_ownership }
  end

  private

  def update_ownership
    change_column_null :addresses, :company_id, true
    remove_check_constraint :addresses, "addressable_type IN ('Company', 'Branch', 'Contact')",
                            name: 'addresses_owner_types'
    add_check_constraint :addresses, "addressable_type IN ('Company', 'Branch', 'Contact', 'UserProfile')",
                         name: 'addresses_owner_types'
    add_check_constraint :addresses, "(addressable_type = 'UserProfile') = (company_id IS NULL)",
                         name: 'addresses_scope'
    add_column :addresses, :owner_profile_id, :virtual,
               type: :bigint, stored: true,
               as: "CASE WHEN addressable_type = 'UserProfile' THEN addressable_id END"
    add_index :addresses, :owner_profile_id
    add_foreign_key :addresses, :user_profiles, column: :owner_profile_id
    primary_index
  end

  def primary_index
    keys = %i[company_id addressable_type addressable_id address_type]
    options = { unique: true, where: 'deleted_at IS NULL AND is_primary', name: 'one_primary_address' }
    remove_index :addresses, keys, **options
    add_index :addresses, keys, **options, nulls_not_distinct: true
  end
end
