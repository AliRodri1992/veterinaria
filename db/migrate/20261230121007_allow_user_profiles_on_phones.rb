class AllowUserProfilesOnPhones < ActiveRecord::Migration[8.1]
  # The stored column rewrites this table. Replace the constraints and unique index
  # under the same lock so no intermediate ownership state is visible.
  def change
    safety_assured { update_ownership }
  end

  private

  def update_ownership
    change_column_null :phones, :company_id, true
    remove_check_constraint :phones, "phoneable_type IN ('Company', 'Branch', 'Contact')", name: 'phones_owner_types'
    add_check_constraint :phones, "phoneable_type IN ('Company', 'Branch', 'Contact', 'UserProfile')",
                         name: 'phones_owner_types'
    add_check_constraint :phones, "(phoneable_type = 'UserProfile') = (company_id IS NULL)", name: 'phones_scope'
    add_check_constraint :phones, "phoneable_type <> 'UserProfile' OR NOT is_public", name: 'private_profile_phones'
    add_column :phones, :owner_profile_id, :virtual,
               type: :bigint, stored: true,
               as: "CASE WHEN phoneable_type = 'UserProfile' THEN phoneable_id END"
    add_index :phones, :owner_profile_id
    add_foreign_key :phones, :user_profiles, column: :owner_profile_id
    primary_index
  end

  def primary_index
    keys = %i[company_id phoneable_type phoneable_id]
    options = { unique: true, where: 'deleted_at IS NULL AND status = 1 AND is_primary', name: 'one_primary_phone' }
    remove_index :phones, keys, **options
    add_index :phones, keys, **options, nulls_not_distinct: true
  end
end
