# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2027_01_02_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "addresses", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id"
    t.string "addressable_type", limit: 100, null: false
    t.bigint "addressable_id", null: false
    t.virtual "owner_branch_id", type: :bigint, as: "\nCASE\n    WHEN ((addressable_type)::text = 'Branch'::text) THEN addressable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.virtual "owner_contact_id", type: :bigint, as: "\nCASE\n    WHEN ((addressable_type)::text = 'Contact'::text) THEN addressable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.integer "address_type", default: 0, null: false
    t.string "label", limit: 100
    t.bigint "country_id", null: false
    t.bigint "administrative_division_id"
    t.bigint "municipality_id"
    t.bigint "city_id"
    t.bigint "postal_code_id"
    t.bigint "settlement_id"
    t.string "street", limit: 200, null: false
    t.string "external_number", limit: 30
    t.string "internal_number", limit: 30
    t.string "address_line_2", limit: 200
    t.string "postal_code_text", limit: 20
    t.string "city_text", limit: 150
    t.string "division_text", limit: 150
    t.string "municipality_text", limit: 150
    t.string "settlement_text", limit: 150
    t.text "references"
    t.decimal "latitude", precision: 9, scale: 6
    t.decimal "longitude", precision: 9, scale: 6
    t.boolean "is_primary", default: false, null: false
    t.datetime "verified_at"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.virtual "owner_profile_id", type: :bigint, as: "\nCASE\n    WHEN ((addressable_type)::text = 'UserProfile'::text) THEN addressable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.index ["addressable_type", "addressable_id"], name: "index_addresses_on_addressable_type_and_addressable_id"
    t.index ["administrative_division_id"], name: "index_addresses_on_administrative_division_id"
    t.index ["city_id"], name: "index_addresses_on_city_id"
    t.index ["company_id", "addressable_type", "addressable_id", "address_type"], name: "one_primary_address", unique: true, where: "((deleted_at IS NULL) AND is_primary)", nulls_not_distinct: true
    t.index ["company_id", "addressable_type", "addressable_id"], name: "idx_on_company_id_addressable_type_addressable_id_8bd78a6a9c"
    t.index ["company_id", "owner_branch_id"], name: "index_addresses_on_company_id_and_owner_branch_id"
    t.index ["company_id", "owner_contact_id"], name: "index_addresses_on_company_id_and_owner_contact_id"
    t.index ["country_id"], name: "index_addresses_on_country_id"
    t.index ["deleted_at"], name: "index_addresses_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["municipality_id"], name: "index_addresses_on_municipality_id"
    t.index ["owner_profile_id"], name: "index_addresses_on_owner_profile_id"
    t.index ["postal_code_id"], name: "index_addresses_on_postal_code_id"
    t.index ["public_id"], name: "index_addresses_on_public_id", unique: true
    t.index ["settlement_id"], name: "index_addresses_on_settlement_id"
    t.check_constraint "(addressable_type::text = 'UserProfile'::text) = (company_id IS NULL)", name: "addresses_scope"
    t.check_constraint "(latitude IS NULL) = (longitude IS NULL)", name: "addresses_coordinate_pair"
    t.check_constraint "address_type >= 0 AND address_type <= 5", name: "addresses_address_type_range"
    t.check_constraint "addressable_type::text <> 'Company'::text OR addressable_id = company_id", name: "addresses_company_owner"
    t.check_constraint "addressable_type::text = ANY (ARRAY['Company'::character varying, 'Branch'::character varying, 'Contact'::character varying, 'UserProfile'::character varying]::text[])", name: "addresses_owner_types"
    t.check_constraint "administrative_division_id IS NULL OR division_text IS NULL", name: "addresses_division_source"
    t.check_constraint "city_id IS NULL OR city_text IS NULL", name: "addresses_city_source"
    t.check_constraint "latitude >= '-90'::integer::numeric AND latitude <= 90::numeric AND longitude >= '-180'::integer::numeric AND longitude <= 180::numeric", name: "addresses_coordinates"
    t.check_constraint "municipality_id IS NULL OR municipality_text IS NULL", name: "addresses_municipality_source"
    t.check_constraint "postal_code_id IS NULL OR postal_code_text IS NULL", name: "addresses_postal_code_source"
    t.check_constraint "settlement_id IS NULL OR settlement_text IS NULL", name: "addresses_settlement_source"
  end

  create_table "administrative_divisions", force: :cascade do |t|
    t.bigint "country_id", null: false
    t.bigint "parent_id"
    t.string "code", null: false
    t.string "name", null: false
    t.string "kind", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id", "code"], name: "index_administrative_divisions_on_country_id_and_code", unique: true
    t.index ["parent_id"], name: "index_administrative_divisions_on_parent_id"
    t.check_constraint "parent_id <> id", name: "divisions_no_self_parent"
  end

  create_table "audits", force: :cascade do |t|
    t.string "auditable_type"
    t.bigint "auditable_id"
    t.string "associated_type"
    t.bigint "associated_id"
    t.string "user_type"
    t.bigint "user_id"
    t.string "username"
    t.string "action"
    t.string "remote_address"
    t.string "request_uuid"
    t.text "comment"
    t.jsonb "audited_changes"
    t.integer "version", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["associated_type", "associated_id"], name: "index_audits_on_associated_type_and_associated_id"
    t.index ["auditable_type", "auditable_id", "version"], name: "index_audits_on_auditable_type_and_auditable_id_and_version"
    t.index ["created_at"], name: "index_audits_on_created_at"
    t.index ["request_uuid"], name: "index_audits_on_request_uuid"
    t.index ["user_type", "user_id"], name: "index_audits_on_user_type_and_user_id"
  end

  create_table "branch_membership_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "role_id", null: false
    t.bigint "tenant_key", default: 0, null: false
    t.integer "scope_type", default: 2, null: false
    t.integer "status", default: 0, null: false
    t.bigint "branch_id", null: false
    t.bigint "branch_membership_id", null: false
    t.bigint "company_id", null: false
    t.datetime "granted_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.bigint "granted_by_id"
    t.bigint "revoked_by_id"
    t.datetime "revoked_at"
    t.string "revocation_reason", limit: 500
    t.datetime "deleted_at"
    t.index ["branch_id", "status"], name: "index_branch_membership_roles_on_branch_id_and_status", where: "(deleted_at IS NULL)"
    t.index ["branch_membership_id", "role_id"], name: "idx_on_branch_membership_id_role_id_0b11921288", unique: true
    t.index ["branch_membership_id", "status"], name: "idx_on_branch_membership_id_status_d41484a7d1", where: "(deleted_at IS NULL)"
    t.index ["company_id", "branch_id", "branch_membership_id"], name: "idx_on_company_id_branch_id_branch_membership_id_2f2fe86163"
    t.index ["company_id", "role_id"], name: "index_branch_membership_roles_on_company_id_and_role_id"
    t.index ["deleted_at"], name: "index_branch_membership_roles_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["ends_at"], name: "index_branch_membership_roles_on_ends_at", where: "((status = 1) AND (ends_at IS NOT NULL) AND (deleted_at IS NULL))"
    t.index ["granted_by_id"], name: "index_branch_membership_roles_on_granted_by_id"
    t.index ["public_id"], name: "index_branch_membership_roles_on_public_id", unique: true
    t.index ["revoked_by_id"], name: "index_branch_membership_roles_on_revoked_by_id"
    t.index ["role_id", "scope_type", "tenant_key"], name: "idx_on_role_id_scope_type_tenant_key_31f8cb10ef"
    t.index ["role_id", "status"], name: "index_branch_membership_roles_on_role_id_and_status", where: "(deleted_at IS NULL)"
    t.check_constraint "ends_at > starts_at", name: "branch_membership_roles_period"
    t.check_constraint "revoked_at IS NULL AND revoked_by_id IS NULL AND revocation_reason IS NULL OR revoked_at >= granted_at AND revoked_at IS NOT NULL AND revoked_by_id IS NOT NULL AND NULLIF(btrim(revocation_reason::text), ''::text) IS NOT NULL", name: "branch_membership_roles_revocation"
    t.check_constraint "scope_type = 2 AND (tenant_key = 0 OR tenant_key = company_id)", name: "branch_membership_roles_scope"
    t.check_constraint "status >= 0 AND status <= 2 AND (status = 2) = (revoked_at IS NOT NULL)", name: "branch_membership_roles_status"
  end

  create_table "branch_memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.integer "status", default: 0, null: false
    t.datetime "activated_at"
    t.datetime "suspended_at"
    t.datetime "deleted_at"
    t.string "suspension_reason", limit: 500
    t.bigint "company_id", null: false
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.bigint "company_membership_id", null: false
    t.bigint "branch_id", null: false
    t.bigint "granted_by_id"
    t.bigint "suspended_by_id"
    t.bigint "revoked_by_id"
    t.datetime "revoked_at"
    t.string "revocation_reason", limit: 500
    t.index ["branch_id", "status"], name: "index_branch_memberships_on_branch_id_and_status", where: "(deleted_at IS NULL)"
    t.index ["company_id", "branch_id", "id"], name: "branch_assignment_target", unique: true
    t.index ["company_id", "branch_id"], name: "index_branch_memberships_on_company_id_and_branch_id"
    t.index ["company_id", "company_membership_id"], name: "idx_on_company_id_company_membership_id_0a137315e6"
    t.index ["company_membership_id", "branch_id"], name: "idx_on_company_membership_id_branch_id_f3192003d2", unique: true
    t.index ["company_membership_id", "status"], name: "index_branch_memberships_on_company_membership_id_and_status", where: "(deleted_at IS NULL)"
    t.index ["deleted_at"], name: "index_branch_memberships_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["ends_at"], name: "index_branch_memberships_on_ends_at", where: "((deleted_at IS NULL) AND (status = 1) AND (ends_at IS NOT NULL))"
    t.index ["granted_by_id"], name: "index_branch_memberships_on_granted_by_id"
    t.index ["public_id"], name: "index_branch_memberships_on_public_id", unique: true
    t.index ["revoked_by_id"], name: "index_branch_memberships_on_revoked_by_id"
    t.index ["suspended_by_id"], name: "index_branch_memberships_on_suspended_by_id"
    t.check_constraint "ends_at > starts_at", name: "branch_memberships_period"
    t.check_constraint "status <> 1 OR activated_at IS NOT NULL", name: "branch_memberships_activation"
    t.check_constraint "status <> 2 OR suspended_at IS NOT NULL AND btrim(COALESCE(suspension_reason, ''::character varying)::text) <> ''::text", name: "branch_memberships_suspension"
    t.check_constraint "status <> 3 OR revoked_at IS NOT NULL AND btrim(COALESCE(revocation_reason, ''::character varying)::text) <> ''::text", name: "branch_memberships_revocation"
    t.check_constraint "status >= 0 AND status <= 3", name: "branch_memberships_status"
  end

  create_table "branch_settings", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.bigint "branch_id", null: false
    t.boolean "inherit_social_profiles", default: true, null: false
    t.bigint "language_id"
    t.bigint "currency_id"
    t.bigint "weight_unit_id"
    t.bigint "temperature_unit_id"
    t.bigint "length_unit_id"
    t.string "date_format", limit: 30
    t.string "decimal_separator", limit: 1
    t.string "thousands_separator", limit: 1
    t.integer "time_format"
    t.integer "first_day_of_week"
    t.integer "appointment_duration"
    t.integer "appointment_interval"
    t.integer "booking_advance_days"
    t.integer "minimum_booking_notice"
    t.integer "cancellation_notice_hours"
    t.boolean "allow_online_booking"
    t.boolean "allow_overbooking"
    t.boolean "enable_email_notifications"
    t.boolean "enable_whatsapp_notifications"
    t.boolean "enable_sms_notifications"
    t.integer "lock_version", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "unique_branch_settings", unique: true
    t.index ["company_id", "branch_id"], name: "index_branch_settings_on_company_id_and_branch_id"
    t.index ["currency_id"], name: "index_branch_settings_on_currency_id"
    t.index ["language_id"], name: "index_branch_settings_on_language_id"
    t.index ["length_unit_id"], name: "index_branch_settings_on_length_unit_id"
    t.index ["public_id"], name: "index_branch_settings_on_public_id", unique: true
    t.index ["temperature_unit_id"], name: "index_branch_settings_on_temperature_unit_id"
    t.index ["weight_unit_id"], name: "index_branch_settings_on_weight_unit_id"
    t.check_constraint "appointment_duration > 0 AND appointment_interval > 0", name: "branch_settings_duration"
    t.check_constraint "booking_advance_days >= 0 AND minimum_booking_notice >= 0 AND cancellation_notice_hours >= 0", name: "branch_settings_notice"
    t.check_constraint "decimal_separator::text <> thousands_separator::text", name: "branch_settings_separators"
    t.check_constraint "first_day_of_week >= 1 AND first_day_of_week <= 7", name: "branch_settings_week"
    t.check_constraint "time_format = ANY (ARRAY[0, 1])", name: "branch_settings_time"
  end

  create_table "branches", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.string "code", limit: 30, null: false
    t.string "name", limit: 150, null: false
    t.bigint "country_id", null: false
    t.string "website", limit: 500
    t.text "description"
    t.integer "status", default: 3, null: false
    t.integer "lock_version", default: 0, null: false
    t.string "email", limit: 254
    t.integer "branch_type", default: 0, null: false
    t.bigint "time_zone_id", null: false
    t.boolean "is_headquarters", default: false, null: false
    t.boolean "provides_emergency_service", default: false, null: false
    t.boolean "emergency_24_hours", default: false, null: false
    t.boolean "is_public", default: false, null: false
    t.date "opened_on"
    t.date "closed_on"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "code"], name: "index_branches_on_company_id_and_code", unique: true, where: "(deleted_at IS NULL)"
    t.index ["company_id", "id"], name: "index_branches_on_company_id_and_id", unique: true
    t.index ["company_id", "status"], name: "index_branches_on_company_id_and_status", where: "(deleted_at IS NULL)"
    t.index ["company_id"], name: "one_active_headquarters", unique: true, where: "((deleted_at IS NULL) AND (status = 1) AND is_headquarters)"
    t.index ["country_id", "is_public"], name: "public_branches", where: "((deleted_at IS NULL) AND (status = 1) AND is_public)"
    t.index ["country_id"], name: "index_branches_on_country_id"
    t.index ["deleted_at"], name: "index_branches_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_branches_on_public_id", unique: true
    t.index ["time_zone_id"], name: "index_branches_on_time_zone_id"
    t.check_constraint "NOT emergency_24_hours OR provides_emergency_service", name: "branches_emergency_service"
    t.check_constraint "branch_type >= 0 AND branch_type <= 7", name: "branches_branch_type_range"
    t.check_constraint "closed_on >= opened_on", name: "branches_dates"
    t.check_constraint "status >= 0 AND status <= 3", name: "branches_status_range"
  end

  create_table "business_hours", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.bigint "branch_id", null: false
    t.integer "day_of_week", null: false
    t.integer "service_type", default: 0, null: false
    t.time "opens_at", null: false
    t.time "closes_at", null: false
    t.boolean "ends_next_day", default: false, null: false
    t.date "effective_from", null: false
    t.date "effective_until"
    t.integer "status", default: 1, null: false
    t.text "notes"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id", "day_of_week", "service_type", "opens_at", "effective_from"], name: "unique_business_opening", unique: true, where: "((deleted_at IS NULL) AND (status = 1))"
    t.index ["branch_id", "effective_from", "effective_until"], name: "idx_on_branch_id_effective_from_effective_until_35aefc5d7f"
    t.index ["company_id", "branch_id"], name: "index_business_hours_on_company_id_and_branch_id"
    t.index ["deleted_at"], name: "index_business_hours_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_business_hours_on_public_id", unique: true
    t.check_constraint "day_of_week >= 1 AND day_of_week <= 7", name: "business_hours_weekday"
    t.check_constraint "effective_until >= effective_from", name: "business_hours_dates"
    t.check_constraint "ends_next_day = (closes_at <= opens_at)", name: "business_hours_interval"
    t.check_constraint "service_type >= 0 AND service_type <= 4", name: "business_hours_service_type_range"
    t.check_constraint "status >= 0 AND status <= 1", name: "business_hours_status_range"
  end

  create_table "cities", force: :cascade do |t|
    t.bigint "administrative_division_id", null: false
    t.bigint "time_zone_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["administrative_division_id", "name"], name: "index_cities_on_administrative_division_id_and_name", unique: true
    t.index ["time_zone_id"], name: "index_cities_on_time_zone_id"
  end

  create_table "companies", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.string "code", limit: 30, null: false
    t.string "name", limit: 150, null: false
    t.bigint "country_id", null: false
    t.string "website", limit: 500
    t.text "description"
    t.integer "status", default: 3, null: false
    t.integer "lock_version", default: 0, null: false
    t.string "legal_name", limit: 255
    t.string "tax_identifier", limit: 50
    t.string "email", limit: 254, null: false
    t.datetime "activated_at"
    t.datetime "suspended_at"
    t.text "suspension_reason"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((email)::text)", name: "index_companies_on_lower_email", where: "(deleted_at IS NULL)"
    t.index ["code"], name: "index_companies_on_code", unique: true
    t.index ["country_id", "tax_identifier"], name: "company_tax_identity", unique: true, where: "(deleted_at IS NULL)"
    t.index ["country_id"], name: "index_companies_on_country_id"
    t.index ["deleted_at"], name: "index_companies_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_companies_on_public_id", unique: true
    t.index ["status"], name: "index_companies_on_status", where: "(deleted_at IS NULL)"
    t.check_constraint "status >= 0 AND status <= 3", name: "companies_status_range"
  end

  create_table "company_membership_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "role_id", null: false
    t.bigint "tenant_key", default: 0, null: false
    t.integer "scope_type", default: 1, null: false
    t.integer "status", default: 0, null: false
    t.bigint "company_membership_id", null: false
    t.bigint "company_id", null: false
    t.datetime "granted_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.bigint "granted_by_id"
    t.bigint "revoked_by_id"
    t.datetime "revoked_at"
    t.string "revocation_reason", limit: 500
    t.datetime "deleted_at"
    t.index ["company_id", "company_membership_id"], name: "idx_on_company_id_company_membership_id_79c5b27e8b"
    t.index ["company_id", "role_id"], name: "index_company_membership_roles_on_company_id_and_role_id"
    t.index ["company_membership_id", "role_id"], name: "idx_on_company_membership_id_role_id_d66d2782b6", unique: true
    t.index ["company_membership_id", "status"], name: "idx_on_company_membership_id_status_72b7162b40", where: "(deleted_at IS NULL)"
    t.index ["deleted_at"], name: "index_company_membership_roles_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["ends_at"], name: "index_company_membership_roles_on_ends_at", where: "((status = 1) AND (ends_at IS NOT NULL) AND (deleted_at IS NULL))"
    t.index ["granted_by_id"], name: "index_company_membership_roles_on_granted_by_id"
    t.index ["public_id"], name: "index_company_membership_roles_on_public_id", unique: true
    t.index ["revoked_by_id"], name: "index_company_membership_roles_on_revoked_by_id"
    t.index ["role_id", "scope_type", "tenant_key"], name: "idx_on_role_id_scope_type_tenant_key_2ecb567d83"
    t.index ["role_id", "status"], name: "index_company_membership_roles_on_role_id_and_status", where: "(deleted_at IS NULL)"
    t.check_constraint "ends_at > starts_at", name: "company_membership_roles_period"
    t.check_constraint "revoked_at IS NULL AND revoked_by_id IS NULL AND revocation_reason IS NULL OR revoked_at >= granted_at AND revoked_at IS NOT NULL AND revoked_by_id IS NOT NULL AND NULLIF(btrim(revocation_reason::text), ''::text) IS NOT NULL", name: "company_membership_roles_revocation"
    t.check_constraint "scope_type = 1 AND (tenant_key = 0 OR tenant_key = company_id)", name: "company_membership_roles_scope"
    t.check_constraint "status >= 0 AND status <= 2 AND (status = 2) = (revoked_at IS NOT NULL)", name: "company_membership_roles_status"
  end

  create_table "company_memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.integer "status", default: 0, null: false
    t.datetime "activated_at"
    t.datetime "suspended_at"
    t.datetime "deleted_at"
    t.string "suspension_reason", limit: 500
    t.bigint "user_id", null: false
    t.bigint "company_id", null: false
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.integer "membership_type", default: 1, null: false
    t.bigint "granted_by_id"
    t.bigint "suspended_by_id"
    t.bigint "revoked_by_id"
    t.datetime "revoked_at"
    t.string "revocation_reason", limit: 500
    t.index ["company_id", "id"], name: "index_company_memberships_on_company_id_and_id", unique: true
    t.index ["company_id", "membership_type"], name: "index_company_memberships_on_company_id_and_membership_type", where: "(deleted_at IS NULL)"
    t.index ["company_id", "status"], name: "index_company_memberships_on_company_id_and_status", where: "(deleted_at IS NULL)"
    t.index ["company_id", "user_id"], name: "index_company_memberships_on_company_id_and_user_id", unique: true
    t.index ["deleted_at"], name: "index_company_memberships_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["ends_at"], name: "index_company_memberships_on_ends_at", where: "((deleted_at IS NULL) AND (status = 1) AND (ends_at IS NOT NULL))"
    t.index ["granted_by_id"], name: "index_company_memberships_on_granted_by_id"
    t.index ["public_id"], name: "index_company_memberships_on_public_id", unique: true
    t.index ["revoked_by_id"], name: "index_company_memberships_on_revoked_by_id"
    t.index ["suspended_by_id"], name: "index_company_memberships_on_suspended_by_id"
    t.index ["user_id", "status"], name: "index_company_memberships_on_user_id_and_status", where: "(deleted_at IS NULL)"
    t.check_constraint "ends_at > starts_at", name: "company_memberships_period"
    t.check_constraint "membership_type <> 0 OR ends_at IS NULL", name: "company_memberships_owner"
    t.check_constraint "membership_type = ANY (ARRAY[0, 1])", name: "company_memberships_type"
    t.check_constraint "status <> 1 OR activated_at IS NOT NULL", name: "company_memberships_activation"
    t.check_constraint "status <> 2 OR suspended_at IS NOT NULL AND btrim(COALESCE(suspension_reason, ''::character varying)::text) <> ''::text", name: "company_memberships_suspension"
    t.check_constraint "status <> 3 OR revoked_at IS NOT NULL AND btrim(COALESCE(revocation_reason, ''::character varying)::text) <> ''::text", name: "company_memberships_revocation"
    t.check_constraint "status >= 0 AND status <= 3", name: "company_memberships_status"
  end

  create_table "company_settings", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.bigint "time_zone_id", null: false
    t.bigint "language_id", null: false
    t.bigint "currency_id", null: false
    t.bigint "weight_unit_id", null: false
    t.bigint "temperature_unit_id", null: false
    t.bigint "length_unit_id", null: false
    t.string "date_format", limit: 30, default: "dd/mm/yyyy", null: false
    t.string "decimal_separator", limit: 1, default: ".", null: false
    t.string "thousands_separator", limit: 1, default: ",", null: false
    t.integer "time_format", default: 1, null: false
    t.integer "first_day_of_week", default: 1, null: false
    t.integer "appointment_duration", default: 30, null: false
    t.integer "appointment_interval", default: 15, null: false
    t.integer "booking_advance_days", default: 30, null: false
    t.integer "minimum_booking_notice", default: 60, null: false
    t.integer "cancellation_notice_hours", default: 24, null: false
    t.boolean "allow_online_booking", default: false, null: false
    t.boolean "allow_overbooking", default: false, null: false
    t.boolean "enable_email_notifications", default: true, null: false
    t.boolean "enable_whatsapp_notifications", default: false, null: false
    t.boolean "enable_sms_notifications", default: false, null: false
    t.integer "lock_version", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_company_settings_on_company_id", unique: true
    t.index ["currency_id"], name: "index_company_settings_on_currency_id"
    t.index ["language_id"], name: "index_company_settings_on_language_id"
    t.index ["length_unit_id"], name: "index_company_settings_on_length_unit_id"
    t.index ["public_id"], name: "index_company_settings_on_public_id", unique: true
    t.index ["temperature_unit_id"], name: "index_company_settings_on_temperature_unit_id"
    t.index ["time_zone_id"], name: "index_company_settings_on_time_zone_id"
    t.index ["weight_unit_id"], name: "index_company_settings_on_weight_unit_id"
    t.check_constraint "appointment_duration > 0 AND appointment_interval > 0", name: "company_settings_duration"
    t.check_constraint "booking_advance_days >= 0 AND minimum_booking_notice >= 0 AND cancellation_notice_hours >= 0", name: "company_settings_notice"
    t.check_constraint "decimal_separator::text <> thousands_separator::text", name: "company_settings_separators"
    t.check_constraint "first_day_of_week >= 1 AND first_day_of_week <= 7", name: "company_settings_week"
    t.check_constraint "time_format = ANY (ARRAY[0, 1])", name: "company_settings_time"
  end

  create_table "contacts", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.string "contactable_type", limit: 100, null: false
    t.bigint "contactable_id", null: false
    t.virtual "owner_branch_id", type: :bigint, as: "\nCASE\n    WHEN ((contactable_type)::text = 'Branch'::text) THEN contactable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.string "first_name", limit: 100, null: false
    t.string "middle_name", limit: 100
    t.string "last_name", limit: 100, null: false
    t.string "second_last_name", limit: 100
    t.string "email", limit: 254
    t.string "job_title", limit: 150
    t.string "department", limit: 150
    t.integer "contact_type", default: 0, null: false
    t.boolean "is_primary", default: false, null: false
    t.text "notes"
    t.integer "status", default: 1, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "company_id, lower((email)::text)", name: "contact_email"
    t.index ["company_id", "contactable_type", "contactable_id", "contact_type"], name: "one_primary_contact", unique: true, where: "((deleted_at IS NULL) AND (status = 1) AND is_primary)"
    t.index ["company_id", "contactable_type", "contactable_id"], name: "idx_on_company_id_contactable_type_contactable_id_d9da5c1ca6"
    t.index ["company_id", "id"], name: "index_contacts_on_company_id_and_id", unique: true
    t.index ["company_id", "owner_branch_id"], name: "index_contacts_on_company_id_and_owner_branch_id"
    t.index ["contactable_type", "contactable_id"], name: "index_contacts_on_contactable_type_and_contactable_id"
    t.index ["deleted_at"], name: "index_contacts_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_contacts_on_public_id", unique: true
    t.check_constraint "contact_type >= 0 AND contact_type <= 8", name: "contacts_contact_type_range"
    t.check_constraint "contactable_type::text <> 'Company'::text OR contactable_id = company_id", name: "contacts_company_owner"
    t.check_constraint "contactable_type::text = ANY (ARRAY['Company'::character varying, 'Branch'::character varying]::text[])", name: "contacts_owner_types"
    t.check_constraint "status >= 0 AND status <= 1", name: "contacts_status_range"
  end

  create_table "countries", force: :cascade do |t|
    t.bigint "language_id", null: false
    t.bigint "currency_id", null: false
    t.string "code", null: false
    t.string "alpha3", null: false
    t.string "name", null: false
    t.string "calling_code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["alpha3"], name: "index_countries_on_alpha3", unique: true
    t.index ["code"], name: "index_countries_on_code", unique: true
    t.index ["currency_id"], name: "index_countries_on_currency_id"
    t.index ["language_id"], name: "index_countries_on_language_id"
  end

  create_table "currencies", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "symbol", null: false
    t.integer "decimal_places", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_currencies_on_code", unique: true
    t.check_constraint "decimal_places >= 0 AND decimal_places <= 6", name: "currencies_decimal_places_range"
  end

  create_table "guardians", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.integer "status", default: 0, null: false
    t.datetime "activated_at"
    t.datetime "suspended_at"
    t.datetime "deleted_at"
    t.string "suspension_reason", limit: 500
    t.bigint "user_id", null: false
    t.bigint "suspended_by_id"
    t.datetime "deactivated_at"
    t.index ["deleted_at"], name: "index_guardians_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_guardians_on_public_id", unique: true
    t.index ["status"], name: "index_guardians_on_status", where: "(deleted_at IS NULL)"
    t.index ["suspended_by_id"], name: "index_guardians_on_suspended_by_id"
    t.index ["user_id"], name: "index_guardians_on_user_id", unique: true
    t.check_constraint "status <> 1 OR activated_at IS NOT NULL", name: "guardians_activation"
    t.check_constraint "status <> 2 OR suspended_at IS NOT NULL AND btrim(COALESCE(suspension_reason, ''::character varying)::text) <> ''::text", name: "guardians_suspension"
    t.check_constraint "status <> 3 OR deactivated_at IS NOT NULL", name: "guardians_inactive"
    t.check_constraint "status >= 0 AND status <= 3", name: "guardians_status"
  end

  create_table "holidays", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.bigint "branch_id"
    t.string "name", limit: 150, null: false
    t.date "holiday_date", null: false
    t.integer "holiday_type", default: 0, null: false
    t.integer "service_type", default: 0, null: false
    t.boolean "is_closed", default: true, null: false
    t.time "opens_at"
    t.time "closes_at"
    t.text "notes"
    t.integer "status", default: 1, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "index_holidays_on_branch_id"
    t.index ["company_id", "branch_id", "holiday_date", "service_type"], name: "one_holiday_per_scope", unique: true, where: "(deleted_at IS NULL)", nulls_not_distinct: true
    t.index ["company_id", "branch_id"], name: "index_holidays_on_company_id_and_branch_id"
    t.index ["deleted_at"], name: "index_holidays_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_holidays_on_public_id", unique: true
    t.check_constraint "holiday_type >= 0 AND holiday_type <= 4", name: "holidays_holiday_type_range"
    t.check_constraint "is_closed AND opens_at IS NULL AND closes_at IS NULL OR NOT is_closed AND opens_at IS NOT NULL AND closes_at IS NOT NULL AND opens_at < closes_at", name: "holidays_hours"
    t.check_constraint "service_type >= 0 AND service_type <= 4", name: "holidays_service_type_range"
    t.check_constraint "status >= 0 AND status <= 1", name: "holidays_status_range"
  end

  create_table "languages", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "native_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "active", default: false, null: false
    t.index ["code"], name: "index_languages_on_code", unique: true
  end

  create_table "login_attempts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "user_id"
    t.bigint "session_id"
    t.string "identifier_digest", limit: 64, null: false
    t.inet "ip_address"
    t.string "user_agent", limit: 512
    t.integer "authentication_method", default: 0, null: false
    t.integer "result", null: false
    t.integer "failure_reason"
    t.string "request_id", limit: 64
    t.index ["created_at"], name: "index_login_attempts_on_created_at"
    t.index ["identifier_digest", "created_at"], name: "index_login_attempts_on_identifier_digest_and_created_at"
    t.index ["ip_address", "created_at"], name: "index_login_attempts_on_ip_address_and_created_at"
    t.index ["request_id"], name: "index_login_attempts_on_request_id"
    t.index ["result", "created_at"], name: "index_login_attempts_on_result_and_created_at"
    t.index ["session_id"], name: "index_login_attempts_on_session_id", unique: true, where: "(session_id IS NOT NULL)"
    t.index ["user_id", "created_at"], name: "index_login_attempts_on_user_id_and_created_at"
    t.check_constraint "(result = 1) = (failure_reason IS NULL)", name: "attempts_outcome"
    t.check_constraint "authentication_method = 0", name: "attempts_method"
    t.check_constraint "failure_reason >= 0 AND failure_reason <= 8", name: "attempts_reason"
    t.check_constraint "identifier_digest::text ~ '^[0-9a-f]{64}$'::text", name: "attempts_identifier"
    t.check_constraint "result <> 1 OR user_id IS NOT NULL", name: "attempts_success_user"
    t.check_constraint "result = 1 OR session_id IS NULL", name: "attempts_failed_session"
    t.check_constraint "result >= 0 AND result <= 3", name: "attempts_result"
  end

  create_table "measurement_categories", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_measurement_categories_on_code", unique: true
  end

  create_table "password_histories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "user_id", null: false
    t.string "password_digest", limit: 255, null: false
    t.integer "change_reason", null: false
    t.index ["user_id", "created_at", "id"], name: "index_password_histories_on_user_id_and_created_at_and_id", order: { created_at: :desc, id: :desc }
    t.check_constraint "change_reason >= 0 AND change_reason <= 3", name: "history_change_reason"
    t.check_constraint "password_digest::text <> ''::text", name: "history_digest"
  end

  create_table "permission_overrides", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id"
    t.bigint "platform_membership_id"
    t.bigint "branch_id"
    t.bigint "company_membership_id"
    t.bigint "branch_membership_id"
    t.string "permission_key", limit: 150, null: false
    t.string "reason", limit: 500, null: false
    t.integer "effect", null: false
    t.bigint "granted_by_id", null: false
    t.datetime "granted_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.bigint "revoked_by_id"
    t.datetime "revoked_at"
    t.string "revocation_reason", limit: 500
    t.datetime "deleted_at"
    t.index ["branch_membership_id", "permission_key"], name: "unique_branch_override", unique: true, where: "((revoked_at IS NULL) AND (deleted_at IS NULL))"
    t.index ["company_id", "branch_id", "branch_membership_id"], name: "idx_on_company_id_branch_id_branch_membership_id_17adc87961"
    t.index ["company_id", "company_membership_id"], name: "idx_on_company_id_company_membership_id_cc6e16d8f3"
    t.index ["company_membership_id", "permission_key"], name: "unique_company_override", unique: true, where: "((revoked_at IS NULL) AND (deleted_at IS NULL))"
    t.index ["deleted_at"], name: "index_permission_overrides_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["ends_at"], name: "index_permission_overrides_on_ends_at", where: "(revoked_at IS NULL)"
    t.index ["granted_by_id"], name: "index_permission_overrides_on_granted_by_id"
    t.index ["permission_key"], name: "index_permission_overrides_on_permission_key"
    t.index ["platform_membership_id", "permission_key"], name: "unique_platform_override", unique: true, where: "((revoked_at IS NULL) AND (deleted_at IS NULL))"
    t.index ["platform_membership_id"], name: "index_permission_overrides_on_platform_membership_id"
    t.index ["public_id"], name: "index_permission_overrides_on_public_id", unique: true
    t.index ["revoked_by_id"], name: "index_permission_overrides_on_revoked_by_id"
    t.check_constraint "(effect = ANY (ARRAY[0, 1])) AND btrim(reason::text) <> ''::text AND (effect = 0 OR ends_at IS NOT NULL)", name: "permission_overrides_effect"
    t.check_constraint "ends_at > starts_at", name: "permission_overrides_period"
    t.check_constraint "num_nonnulls(platform_membership_id, company_membership_id, branch_membership_id) = 1 AND (platform_membership_id IS NULL) = (company_id IS NOT NULL) AND (branch_membership_id IS NULL) = (branch_id IS NULL)", name: "permission_overrides_target"
    t.check_constraint "permission_key::text ~ '^[a-z][a-z0-9_]*[.][a-z][a-z0-9_]*$'::text", name: "permission_overrides_key"
    t.check_constraint "revoked_at IS NULL AND revoked_by_id IS NULL AND revocation_reason IS NULL OR revoked_at >= granted_at AND revoked_at IS NOT NULL AND revoked_by_id IS NOT NULL AND NULLIF(btrim(revocation_reason::text), ''::text) IS NOT NULL", name: "permission_overrides_revocation"
  end

  create_table "phones", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id"
    t.string "phoneable_type", limit: 100, null: false
    t.bigint "phoneable_id", null: false
    t.virtual "owner_branch_id", type: :bigint, as: "\nCASE\n    WHEN ((phoneable_type)::text = 'Branch'::text) THEN phoneable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.virtual "owner_contact_id", type: :bigint, as: "\nCASE\n    WHEN ((phoneable_type)::text = 'Contact'::text) THEN phoneable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.bigint "country_id", null: false
    t.string "number", limit: 16, null: false
    t.string "extension", limit: 15
    t.integer "phone_type", default: 0, null: false
    t.string "label", limit: 100
    t.boolean "is_primary", default: false, null: false
    t.boolean "has_whatsapp", default: false, null: false
    t.boolean "is_public", default: false, null: false
    t.datetime "verified_at"
    t.integer "status", default: 1, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.virtual "owner_profile_id", type: :bigint, as: "\nCASE\n    WHEN ((phoneable_type)::text = 'UserProfile'::text) THEN phoneable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.index ["company_id", "number"], name: "index_phones_on_company_id_and_number"
    t.index ["company_id", "owner_branch_id"], name: "index_phones_on_company_id_and_owner_branch_id"
    t.index ["company_id", "owner_contact_id"], name: "index_phones_on_company_id_and_owner_contact_id"
    t.index ["company_id", "phoneable_type", "phoneable_id", "number", "extension"], name: "distinct_owner_phone", unique: true, where: "(deleted_at IS NULL)", nulls_not_distinct: true
    t.index ["company_id", "phoneable_type", "phoneable_id"], name: "index_phones_on_company_id_and_phoneable_type_and_phoneable_id"
    t.index ["company_id", "phoneable_type", "phoneable_id"], name: "one_primary_phone", unique: true, where: "((deleted_at IS NULL) AND (status = 1) AND is_primary)", nulls_not_distinct: true
    t.index ["country_id"], name: "index_phones_on_country_id"
    t.index ["deleted_at"], name: "index_phones_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["owner_profile_id"], name: "index_phones_on_owner_profile_id"
    t.index ["phoneable_type", "phoneable_id"], name: "index_phones_on_phoneable_type_and_phoneable_id"
    t.index ["public_id"], name: "index_phones_on_public_id", unique: true
    t.check_constraint "(phoneable_type::text = 'UserProfile'::text) = (company_id IS NULL)", name: "phones_scope"
    t.check_constraint "number::text ~ '^[+][1-9][0-9]{1,14}$'::text", name: "phones_e164_number"
    t.check_constraint "phone_type >= 0 AND phone_type <= 5", name: "phones_phone_type_range"
    t.check_constraint "phoneable_type::text <> 'Company'::text OR phoneable_id = company_id", name: "phones_company_owner"
    t.check_constraint "phoneable_type::text <> 'UserProfile'::text OR NOT is_public", name: "private_profile_phones"
    t.check_constraint "phoneable_type::text = ANY (ARRAY['Company'::character varying, 'Branch'::character varying, 'Contact'::character varying, 'UserProfile'::character varying]::text[])", name: "phones_owner_types"
    t.check_constraint "status >= 0 AND status <= 1", name: "phones_status_range"
  end

  create_table "platform_membership_roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "role_id", null: false
    t.bigint "tenant_key", default: 0, null: false
    t.integer "scope_type", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.bigint "platform_membership_id", null: false
    t.datetime "granted_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "starts_at"
    t.datetime "ends_at"
    t.bigint "granted_by_id"
    t.bigint "revoked_by_id"
    t.datetime "revoked_at"
    t.string "revocation_reason", limit: 500
    t.datetime "deleted_at"
    t.index ["deleted_at"], name: "index_platform_membership_roles_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["ends_at"], name: "index_platform_membership_roles_on_ends_at", where: "((status = 1) AND (ends_at IS NOT NULL) AND (deleted_at IS NULL))"
    t.index ["granted_by_id"], name: "index_platform_membership_roles_on_granted_by_id"
    t.index ["platform_membership_id", "role_id"], name: "idx_on_platform_membership_id_role_id_324cb60c40", unique: true
    t.index ["platform_membership_id", "status"], name: "idx_on_platform_membership_id_status_af16bab601", where: "(deleted_at IS NULL)"
    t.index ["public_id"], name: "index_platform_membership_roles_on_public_id", unique: true
    t.index ["revoked_by_id"], name: "index_platform_membership_roles_on_revoked_by_id"
    t.index ["role_id", "scope_type", "tenant_key"], name: "idx_on_role_id_scope_type_tenant_key_431f6eeb6e"
    t.index ["role_id", "status"], name: "index_platform_membership_roles_on_role_id_and_status", where: "(deleted_at IS NULL)"
    t.check_constraint "ends_at > starts_at", name: "platform_membership_roles_period"
    t.check_constraint "revoked_at IS NULL AND revoked_by_id IS NULL AND revocation_reason IS NULL OR revoked_at >= granted_at AND revoked_at IS NOT NULL AND revoked_by_id IS NOT NULL AND NULLIF(btrim(revocation_reason::text), ''::text) IS NOT NULL", name: "platform_membership_roles_revocation"
    t.check_constraint "scope_type = 0 AND tenant_key = 0", name: "platform_membership_roles_scope"
    t.check_constraint "status >= 0 AND status <= 2 AND (status = 2) = (revoked_at IS NOT NULL)", name: "platform_membership_roles_status"
  end

  create_table "platform_memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.integer "status", default: 0, null: false
    t.datetime "activated_at"
    t.datetime "suspended_at"
    t.datetime "deleted_at"
    t.string "suspension_reason", limit: 500
    t.bigint "user_id", null: false
    t.bigint "granted_by_id"
    t.bigint "suspended_by_id"
    t.bigint "revoked_by_id"
    t.datetime "revoked_at"
    t.string "revocation_reason", limit: 500
    t.index ["deleted_at"], name: "index_platform_memberships_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["granted_by_id"], name: "index_platform_memberships_on_granted_by_id"
    t.index ["public_id"], name: "index_platform_memberships_on_public_id", unique: true
    t.index ["revoked_by_id"], name: "index_platform_memberships_on_revoked_by_id"
    t.index ["status"], name: "index_platform_memberships_on_status", where: "(deleted_at IS NULL)"
    t.index ["suspended_by_id"], name: "index_platform_memberships_on_suspended_by_id"
    t.index ["user_id"], name: "index_platform_memberships_on_user_id", unique: true
    t.check_constraint "status <> 1 OR activated_at IS NOT NULL", name: "platform_memberships_activation"
    t.check_constraint "status <> 2 OR suspended_at IS NOT NULL AND btrim(COALESCE(suspension_reason, ''::character varying)::text) <> ''::text", name: "platform_memberships_suspension"
    t.check_constraint "status <> 3 OR revoked_at IS NOT NULL AND btrim(COALESCE(revocation_reason, ''::character varying)::text) <> ''::text", name: "platform_memberships_revocation"
    t.check_constraint "status >= 0 AND status <= 3", name: "platform_memberships_status"
  end

  create_table "postal_codes", force: :cascade do |t|
    t.bigint "country_id", null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id", "code"], name: "index_postal_codes_on_country_id_and_code", unique: true
  end

  create_table "role_permissions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "role_id", null: false
    t.bigint "granted_by_id"
    t.string "permission_key", limit: 150, null: false
    t.index ["granted_by_id"], name: "index_role_permissions_on_granted_by_id"
    t.index ["permission_key", "role_id"], name: "index_role_permissions_on_permission_key_and_role_id"
    t.index ["public_id"], name: "index_role_permissions_on_public_id", unique: true
    t.index ["role_id", "permission_key"], name: "index_role_permissions_on_role_id_and_permission_key", unique: true
    t.check_constraint "permission_key::text ~ '^[a-z][a-z0-9_]*[.][a-z][a-z0-9_]*$'::text", name: "role_permissions_key"
  end

  create_table "roles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id"
    t.string "code", limit: 80, null: false
    t.string "name", limit: 100
    t.string "description", limit: 500
    t.integer "scope_type", null: false
    t.integer "status", default: 0, null: false
    t.integer "position", default: 0, null: false
    t.integer "lock_version", default: 0, null: false
    t.boolean "system_role", default: false, null: false
    t.boolean "protected_role", default: false, null: false
    t.datetime "deleted_at"
    t.bigint "created_by_id"
    t.bigint "updated_by_id"
    t.virtual "tenant_key", type: :bigint, as: "COALESCE(company_id, (0)::bigint)", stored: true
    t.index ["company_id", "scope_type", "code"], name: "index_roles_on_company_id_and_scope_type_and_code", unique: true, nulls_not_distinct: true
    t.index ["company_id", "status"], name: "index_roles_on_company_id_and_status", where: "(deleted_at IS NULL)"
    t.index ["created_by_id"], name: "index_roles_on_created_by_id"
    t.index ["deleted_at"], name: "index_roles_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["id", "scope_type", "tenant_key"], name: "role_assignment_target", unique: true
    t.index ["public_id"], name: "index_roles_on_public_id", unique: true
    t.index ["scope_type", "status", "position"], name: "index_roles_on_scope_type_and_status_and_position", where: "(deleted_at IS NULL)"
    t.index ["updated_by_id"], name: "index_roles_on_updated_by_id"
    t.check_constraint "(status = ANY (ARRAY[0, 1])) AND scope_type >= 0 AND scope_type <= 2 AND \"position\" >= 0 AND lock_version >= 0", name: "roles_state"
    t.check_constraint "NOT protected_role OR status = 1 AND deleted_at IS NULL", name: "roles_protected"
    t.check_constraint "code::text ~ '^[a-z][a-z0-9]*(_[a-z0-9]+)*$'::text", name: "roles_code"
    t.check_constraint "system_role AND company_id IS NULL OR NOT system_role AND NOT protected_role AND company_id IS NOT NULL AND company_id > 0 AND (scope_type = ANY (ARRAY[1, 2])) AND NULLIF(btrim(name::text), ''::text) IS NOT NULL", name: "roles_tenant"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "user_id", null: false
    t.string "token_digest", limit: 64, null: false
    t.inet "ip_address"
    t.string "user_agent", limit: 512
    t.string "device_name", limit: 150
    t.integer "device_type", default: 0, null: false
    t.string "browser", limit: 100
    t.string "operating_system", limit: 100
    t.boolean "remember_me", default: false, null: false
    t.datetime "authenticated_at", null: false
    t.datetime "last_activity_at", null: false
    t.datetime "expires_at", null: false
    t.datetime "idle_expires_at", null: false
    t.datetime "revoked_at"
    t.integer "revocation_reason"
    t.bigint "revoked_by_id"
    t.integer "current_portal"
    t.bigint "current_company_id"
    t.bigint "current_branch_id"
    t.datetime "context_changed_at"
    t.index ["current_branch_id", "user_id"], name: "index_sessions_on_current_branch_id_and_user_id", where: "(revoked_at IS NULL)"
    t.index ["current_branch_id"], name: "index_sessions_on_current_branch_id"
    t.index ["current_company_id", "current_branch_id"], name: "index_sessions_on_current_company_id_and_current_branch_id"
    t.index ["current_company_id", "user_id"], name: "index_sessions_on_current_company_id_and_user_id", where: "(revoked_at IS NULL)"
    t.index ["expires_at"], name: "index_sessions_on_expires_at", where: "(revoked_at IS NULL)"
    t.index ["idle_expires_at"], name: "index_sessions_on_idle_expires_at", where: "(revoked_at IS NULL)"
    t.index ["public_id"], name: "index_sessions_on_public_id", unique: true
    t.index ["revoked_at"], name: "index_sessions_on_revoked_at", where: "(revoked_at IS NOT NULL)"
    t.index ["revoked_by_id"], name: "index_sessions_on_revoked_by_id"
    t.index ["token_digest"], name: "index_sessions_on_token_digest", unique: true
    t.index ["user_id", "current_portal"], name: "index_sessions_on_user_id_and_current_portal", where: "(revoked_at IS NULL)"
    t.index ["user_id", "last_activity_at"], name: "index_sessions_on_user_id_and_last_activity_at", where: "(revoked_at IS NULL)"
    t.index ["user_id"], name: "index_sessions_on_user_id"
    t.check_constraint "(revoked_at IS NULL) = (revocation_reason IS NULL)", name: "sessions_revocation"
    t.check_constraint "\nCASE\n    WHEN current_portal = 1 THEN current_company_id IS NOT NULL AND current_branch_id IS NOT NULL\n    ELSE (current_portal IS NULL OR (current_portal = ANY (ARRAY[0, 2]))) AND current_company_id IS NULL AND current_branch_id IS NULL\nEND", name: "sessions_context"
    t.check_constraint "authenticated_at <= last_activity_at AND last_activity_at < idle_expires_at", name: "sessions_activity"
    t.check_constraint "device_type >= 0 AND device_type <= 4", name: "sessions_device"
    t.check_constraint "idle_expires_at <= expires_at", name: "sessions_expiration"
    t.check_constraint "revocation_reason >= 0 AND revocation_reason <= 9", name: "sessions_reason"
    t.check_constraint "token_digest::text ~ '^[0-9a-f]{64}$'::text", name: "sessions_token"
  end

  create_table "settlement_types", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_settlement_types_on_code", unique: true
  end

  create_table "settlements", force: :cascade do |t|
    t.bigint "postal_code_id", null: false
    t.bigint "city_id", null: false
    t.bigint "settlement_type_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["city_id"], name: "index_settlements_on_city_id"
    t.index ["postal_code_id", "city_id", "settlement_type_id", "name"], name: "unique_settlement_identity", unique: true
    t.index ["settlement_type_id"], name: "index_settlements_on_settlement_type_id"
  end

  create_table "social_networks", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.string "code", limit: 50, null: false
    t.string "name", limit: 100, null: false
    t.string "icon", limit: 100
    t.string "base_url", limit: 500
    t.integer "position", default: 0, null: false
    t.integer "status", default: 1, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_social_networks_on_code", unique: true
    t.index ["deleted_at"], name: "index_social_networks_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_social_networks_on_public_id", unique: true
    t.index ["status", "position"], name: "index_social_networks_on_status_and_position"
    t.check_constraint "\"position\" >= 0", name: "social_networks_position"
    t.check_constraint "status >= 0 AND status <= 1", name: "social_networks_status_range"
  end

  create_table "social_profiles", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.string "socialable_type", limit: 100, null: false
    t.bigint "socialable_id", null: false
    t.virtual "owner_branch_id", type: :bigint, as: "\nCASE\n    WHEN ((socialable_type)::text = 'Branch'::text) THEN socialable_id\n    ELSE NULL::bigint\nEND", stored: true
    t.bigint "social_network_id", null: false
    t.string "username", limit: 150
    t.string "url", limit: 2048, null: false
    t.string "label", limit: 100
    t.integer "position", default: 0, null: false
    t.boolean "is_public", default: false, null: false
    t.integer "status", default: 1, null: false
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "owner_branch_id"], name: "index_social_profiles_on_company_id_and_owner_branch_id"
    t.index ["company_id", "socialable_type", "socialable_id", "social_network_id"], name: "one_profile_per_network", unique: true, where: "(deleted_at IS NULL)"
    t.index ["company_id", "socialable_type", "socialable_id"], name: "idx_on_company_id_socialable_type_socialable_id_3a8cd4a4f0"
    t.index ["deleted_at"], name: "index_social_profiles_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_social_profiles_on_public_id", unique: true
    t.index ["social_network_id"], name: "index_social_profiles_on_social_network_id"
    t.index ["socialable_type", "socialable_id"], name: "index_social_profiles_on_socialable_type_and_socialable_id"
    t.check_constraint "\"position\" >= 0", name: "social_profiles_position"
    t.check_constraint "socialable_type::text <> 'Company'::text OR socialable_id = company_id", name: "social_profiles_company_owner"
    t.check_constraint "socialable_type::text = ANY (ARRAY['Company'::character varying, 'Branch'::character varying]::text[])", name: "social_profiles_owner_types"
    t.check_constraint "status >= 0 AND status <= 1", name: "social_profiles_status_range"
  end

  create_table "special_closures", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "company_id", null: false
    t.bigint "branch_id", null: false
    t.string "title", limit: 150, null: false
    t.text "reason", null: false
    t.integer "closure_type", default: 0, null: false
    t.integer "service_type"
    t.datetime "starts_at", null: false
    t.datetime "ends_at"
    t.boolean "affects_emergencies", default: false, null: false
    t.boolean "is_public", default: false, null: false
    t.text "public_message"
    t.datetime "cancelled_at"
    t.text "cancellation_reason"
    t.datetime "deleted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id", "ends_at"], name: "index_special_closures_on_branch_id_and_ends_at", where: "((deleted_at IS NULL) AND (cancelled_at IS NULL))"
    t.index ["branch_id", "service_type", "starts_at"], name: "idx_on_branch_id_service_type_starts_at_282d36d5d9", where: "((deleted_at IS NULL) AND (cancelled_at IS NULL))"
    t.index ["branch_id", "starts_at"], name: "index_special_closures_on_branch_id_and_starts_at", where: "((deleted_at IS NULL) AND (cancelled_at IS NULL))"
    t.index ["branch_id"], name: "index_special_closures_on_branch_id"
    t.index ["company_id", "branch_id"], name: "index_special_closures_on_company_id_and_branch_id"
    t.index ["deleted_at"], name: "index_special_closures_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["public_id"], name: "index_special_closures_on_public_id", unique: true
    t.check_constraint "NOT is_public OR public_message IS NOT NULL", name: "special_closures_message"
    t.check_constraint "closure_type >= 0 AND closure_type <= 7", name: "special_closures_closure_type_range"
    t.check_constraint "ends_at > starts_at", name: "special_closures_interval"
    t.check_constraint "service_type <> 1 OR affects_emergencies", name: "special_closures_emergency"
    t.check_constraint "service_type >= 0 AND service_type <= 4", name: "special_closures_service"
  end

  create_table "time_zones", force: :cascade do |t|
    t.string "identifier", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["identifier"], name: "index_time_zones_on_identifier", unique: true
  end

  create_table "translation_namespaces", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_translation_namespaces_on_code", unique: true
  end

  create_table "translations", force: :cascade do |t|
    t.bigint "translation_namespace_id", null: false
    t.bigint "language_id", null: false
    t.string "key", null: false
    t.text "value", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["language_id"], name: "index_translations_on_language_id"
    t.index ["translation_namespace_id", "language_id", "key"], name: "unique_translation_identity", unique: true
  end

  create_table "units_of_measure", force: :cascade do |t|
    t.bigint "measurement_category_id", null: false
    t.string "code", null: false
    t.string "name", null: false
    t.string "symbol", null: false
    t.decimal "factor", precision: 30, scale: 12, null: false
    t.decimal "offset", precision: 30, scale: 12, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["measurement_category_id", "code"], name: "index_units_of_measure_on_measurement_category_id_and_code", unique: true
    t.check_constraint "factor > 0::numeric", name: "units_positive_factor"
  end

  create_table "user_profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "user_id", null: false
    t.string "first_name", limit: 100, null: false
    t.string "middle_name", limit: 100
    t.string "last_name", limit: 100, null: false
    t.string "second_last_name", limit: 100
    t.string "display_name", limit: 150
    t.date "birth_date"
    t.bigint "country_id"
    t.text "bio"
    t.index ["country_id"], name: "index_user_profiles_on_country_id"
    t.index ["last_name", "first_name"], name: "index_user_profiles_on_last_name_and_first_name"
    t.index ["public_id"], name: "index_user_profiles_on_public_id", unique: true
    t.index ["user_id"], name: "index_user_profiles_on_user_id", unique: true
    t.check_constraint "TRIM(BOTH FROM first_name) <> ''::text AND TRIM(BOTH FROM last_name) <> ''::text", name: "profiles_names"
    t.check_constraint "char_length(bio) <= 1000", name: "profiles_bio"
  end

  create_table "user_settings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.bigint "user_id", null: false
    t.bigint "language_id"
    t.bigint "time_zone_id"
    t.string "date_format", limit: 30
    t.integer "time_format"
    t.integer "first_day_of_week"
    t.integer "theme", default: 0, null: false
    t.boolean "sidebar_collapsed", default: false, null: false
    t.integer "density", default: 0, null: false
    t.integer "font_size", default: 1, null: false
    t.integer "records_per_page", default: 25, null: false
    t.boolean "reduce_motion", default: false, null: false
    t.boolean "high_contrast", default: false, null: false
    t.boolean "enable_email_notifications", default: true, null: false
    t.boolean "enable_push_notifications", default: false, null: false
    t.boolean "enable_sms_notifications", default: false, null: false
    t.boolean "enable_whatsapp_notifications", default: false, null: false
    t.boolean "enable_sound_notifications", default: false, null: false
    t.integer "preferred_portal"
    t.bigint "preferred_company_id"
    t.bigint "preferred_branch_id"
    t.index ["language_id"], name: "index_user_settings_on_language_id"
    t.index ["preferred_branch_id"], name: "index_user_settings_on_preferred_branch_id"
    t.index ["preferred_company_id", "preferred_branch_id"], name: "idx_on_preferred_company_id_preferred_branch_id_cb7a5cb5b1"
    t.index ["public_id"], name: "index_user_settings_on_public_id", unique: true
    t.index ["time_zone_id"], name: "index_user_settings_on_time_zone_id"
    t.index ["user_id"], name: "index_user_settings_on_user_id", unique: true
    t.check_constraint "\nCASE\n    WHEN preferred_portal = 1 THEN preferred_branch_id IS NULL OR preferred_company_id IS NOT NULL\n    ELSE (preferred_portal IS NULL OR (preferred_portal = ANY (ARRAY[0, 2]))) AND preferred_company_id IS NULL AND preferred_branch_id IS NULL\nEND", name: "user_settings_context"
    t.check_constraint "date_format::text = ANY (ARRAY['dd/mm/yyyy'::character varying, 'mm/dd/yyyy'::character varying, 'yyyy-mm-dd'::character varying]::text[])", name: "settings_date_format"
    t.check_constraint "density >= 0 AND density <= 2", name: "settings_density"
    t.check_constraint "first_day_of_week >= 1 AND first_day_of_week <= 7", name: "settings_week"
    t.check_constraint "font_size >= 0 AND font_size <= 3", name: "settings_font"
    t.check_constraint "records_per_page = ANY (ARRAY[10, 25, 50, 100])", name: "settings_page_size"
    t.check_constraint "theme >= 0 AND theme <= 2", name: "settings_theme"
    t.check_constraint "time_format = ANY (ARRAY[0, 1])", name: "settings_time_format"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.string "email", limit: 254, null: false
    t.string "password_digest", limit: 255, null: false
    t.integer "status", default: 0, null: false
    t.datetime "email_verified_at"
    t.datetime "verification_sent_at"
    t.integer "verification_version", default: 0, null: false
    t.string "pending_email", limit: 254
    t.datetime "password_changed_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.datetime "password_reset_sent_at"
    t.integer "password_reset_version", default: 0, null: false
    t.integer "failed_login_attempts", default: 0, null: false
    t.datetime "failed_login_window_started_at"
    t.datetime "last_failed_login_at"
    t.datetime "locked_until"
    t.datetime "last_login_at"
    t.datetime "activated_at"
    t.datetime "suspended_at"
    t.text "suspension_reason"
    t.datetime "deleted_at"
    t.index "lower((email)::text)", name: "unique_user_email", unique: true
    t.index ["deleted_at"], name: "index_users_on_deleted_at", where: "(deleted_at IS NOT NULL)"
    t.index ["last_login_at"], name: "index_users_on_last_login_at", where: "(deleted_at IS NULL)"
    t.index ["locked_until"], name: "index_users_on_locked_until", where: "(locked_until IS NOT NULL)"
    t.index ["public_id"], name: "index_users_on_public_id", unique: true
    t.index ["status"], name: "index_users_on_status", where: "(deleted_at IS NULL)"
    t.index ["verification_sent_at"], name: "index_users_on_verification_sent_at", where: "((status = 0) AND (deleted_at IS NULL))"
    t.check_constraint "email::text = lower(TRIM(BOTH FROM email)) AND email::text <> ''::text AND password_digest::text <> ''::text", name: "users_identity"
    t.check_constraint "lower(pending_email::text) <> email::text", name: "users_pending_email"
    t.check_constraint "status <> 1 OR email_verified_at IS NOT NULL", name: "users_verified"
    t.check_constraint "status <> 2 OR suspended_at IS NOT NULL AND COALESCE(TRIM(BOTH FROM suspension_reason), ''::text) <> ''::text", name: "users_suspended"
    t.check_constraint "status >= 0 AND status <= 3", name: "users_status"
    t.check_constraint "verification_version >= 0 AND password_reset_version >= 0 AND failed_login_attempts >= 0", name: "users_counters"
  end

  create_table "waitlist_entries", force: :cascade do |t|
    t.uuid "public_id", default: -> { "gen_random_uuid()" }, null: false
    t.string "full_name", limit: 150, null: false
    t.string "clinic", limit: 150, null: false
    t.string "email", limit: 254, null: false
    t.string "phone", limit: 25
    t.integer "branches"
    t.string "plan"
    t.datetime "consented_at", null: false
    t.string "notice_version", null: false
    t.string "status", default: "registered", null: false
    t.datetime "followed_at"
    t.uuid "invitation"
    t.integer "lock_version", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_waitlist_entries_on_created_at"
    t.index ["email"], name: "index_waitlist_entries_on_email", unique: true
    t.index ["plan"], name: "index_waitlist_entries_on_plan"
    t.index ["public_id"], name: "index_waitlist_entries_on_public_id", unique: true
    t.index ["status", "created_at"], name: "index_waitlist_entries_on_status_and_created_at"
    t.check_constraint "branches > 0", name: "waitlist_positive_branches"
    t.check_constraint "email::text = lower(TRIM(BOTH FROM email))", name: "waitlist_normalized_email"
    t.check_constraint "plan::text = ANY (ARRAY['Básico'::character varying, 'Profesional'::character varying, 'Empresarial'::character varying]::text[])", name: "waitlist_plan"
    t.check_constraint "status::text = ANY (ARRAY['registered'::character varying, 'contacted'::character varying, 'invited'::character varying, 'enabled'::character varying, 'converted'::character varying, 'uninterested'::character varying, 'cancelled'::character varying]::text[])", name: "waitlist_status"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "addresses", "administrative_divisions"
  add_foreign_key "addresses", "administrative_divisions", column: "municipality_id"
  add_foreign_key "addresses", "branches", column: ["company_id", "owner_branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "addresses", "cities"
  add_foreign_key "addresses", "companies"
  add_foreign_key "addresses", "contacts", column: ["company_id", "owner_contact_id"], primary_key: ["company_id", "id"]
  add_foreign_key "addresses", "countries"
  add_foreign_key "addresses", "postal_codes"
  add_foreign_key "addresses", "settlements"
  add_foreign_key "addresses", "user_profiles", column: "owner_profile_id"
  add_foreign_key "administrative_divisions", "administrative_divisions", column: "parent_id"
  add_foreign_key "administrative_divisions", "countries"
  add_foreign_key "branch_membership_roles", "branch_memberships", column: ["company_id", "branch_id", "branch_membership_id"], primary_key: ["company_id", "branch_id", "id"]
  add_foreign_key "branch_membership_roles", "branches", column: ["company_id", "branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "branch_membership_roles", "companies"
  add_foreign_key "branch_membership_roles", "roles", column: ["role_id", "scope_type", "tenant_key"], primary_key: ["id", "scope_type", "tenant_key"]
  add_foreign_key "branch_membership_roles", "users", column: "granted_by_id"
  add_foreign_key "branch_membership_roles", "users", column: "revoked_by_id"
  add_foreign_key "branch_memberships", "branches", column: ["company_id", "branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "branch_memberships", "companies"
  add_foreign_key "branch_memberships", "company_memberships", column: ["company_id", "company_membership_id"], primary_key: ["company_id", "id"]
  add_foreign_key "branch_memberships", "users", column: "granted_by_id"
  add_foreign_key "branch_memberships", "users", column: "revoked_by_id"
  add_foreign_key "branch_memberships", "users", column: "suspended_by_id"
  add_foreign_key "branch_settings", "branches"
  add_foreign_key "branch_settings", "branches", column: ["company_id", "branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "branch_settings", "companies"
  add_foreign_key "branch_settings", "currencies"
  add_foreign_key "branch_settings", "languages"
  add_foreign_key "branch_settings", "units_of_measure", column: "length_unit_id"
  add_foreign_key "branch_settings", "units_of_measure", column: "temperature_unit_id"
  add_foreign_key "branch_settings", "units_of_measure", column: "weight_unit_id"
  add_foreign_key "branches", "companies"
  add_foreign_key "branches", "countries"
  add_foreign_key "branches", "time_zones"
  add_foreign_key "business_hours", "branches"
  add_foreign_key "business_hours", "branches", column: ["company_id", "branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "business_hours", "companies"
  add_foreign_key "cities", "administrative_divisions"
  add_foreign_key "cities", "time_zones"
  add_foreign_key "companies", "countries"
  add_foreign_key "company_membership_roles", "companies"
  add_foreign_key "company_membership_roles", "company_memberships", column: ["company_id", "company_membership_id"], primary_key: ["company_id", "id"]
  add_foreign_key "company_membership_roles", "roles", column: ["role_id", "scope_type", "tenant_key"], primary_key: ["id", "scope_type", "tenant_key"]
  add_foreign_key "company_membership_roles", "users", column: "granted_by_id"
  add_foreign_key "company_membership_roles", "users", column: "revoked_by_id"
  add_foreign_key "company_memberships", "companies"
  add_foreign_key "company_memberships", "users"
  add_foreign_key "company_memberships", "users", column: "granted_by_id"
  add_foreign_key "company_memberships", "users", column: "revoked_by_id"
  add_foreign_key "company_memberships", "users", column: "suspended_by_id"
  add_foreign_key "company_settings", "companies"
  add_foreign_key "company_settings", "currencies"
  add_foreign_key "company_settings", "languages"
  add_foreign_key "company_settings", "time_zones"
  add_foreign_key "company_settings", "units_of_measure", column: "length_unit_id"
  add_foreign_key "company_settings", "units_of_measure", column: "temperature_unit_id"
  add_foreign_key "company_settings", "units_of_measure", column: "weight_unit_id"
  add_foreign_key "contacts", "branches", column: ["company_id", "owner_branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "contacts", "companies"
  add_foreign_key "countries", "currencies"
  add_foreign_key "countries", "languages"
  add_foreign_key "guardians", "users"
  add_foreign_key "guardians", "users", column: "suspended_by_id"
  add_foreign_key "holidays", "branches"
  add_foreign_key "holidays", "branches", column: ["company_id", "branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "holidays", "companies"
  add_foreign_key "login_attempts", "sessions", on_delete: :nullify
  add_foreign_key "login_attempts", "users"
  add_foreign_key "password_histories", "users"
  add_foreign_key "permission_overrides", "branch_memberships", column: ["company_id", "branch_id", "branch_membership_id"], primary_key: ["company_id", "branch_id", "id"]
  add_foreign_key "permission_overrides", "branches", column: ["company_id", "branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "permission_overrides", "companies"
  add_foreign_key "permission_overrides", "company_memberships", column: ["company_id", "company_membership_id"], primary_key: ["company_id", "id"]
  add_foreign_key "permission_overrides", "platform_memberships"
  add_foreign_key "permission_overrides", "users", column: "granted_by_id"
  add_foreign_key "permission_overrides", "users", column: "revoked_by_id"
  add_foreign_key "phones", "branches", column: ["company_id", "owner_branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "phones", "companies"
  add_foreign_key "phones", "contacts", column: ["company_id", "owner_contact_id"], primary_key: ["company_id", "id"]
  add_foreign_key "phones", "countries"
  add_foreign_key "phones", "user_profiles", column: "owner_profile_id"
  add_foreign_key "platform_membership_roles", "platform_memberships"
  add_foreign_key "platform_membership_roles", "roles", column: ["role_id", "scope_type", "tenant_key"], primary_key: ["id", "scope_type", "tenant_key"]
  add_foreign_key "platform_membership_roles", "users", column: "granted_by_id"
  add_foreign_key "platform_membership_roles", "users", column: "revoked_by_id"
  add_foreign_key "platform_memberships", "users"
  add_foreign_key "platform_memberships", "users", column: "granted_by_id"
  add_foreign_key "platform_memberships", "users", column: "revoked_by_id"
  add_foreign_key "platform_memberships", "users", column: "suspended_by_id"
  add_foreign_key "postal_codes", "countries"
  add_foreign_key "role_permissions", "roles"
  add_foreign_key "role_permissions", "users", column: "granted_by_id"
  add_foreign_key "roles", "companies"
  add_foreign_key "roles", "users", column: "created_by_id"
  add_foreign_key "roles", "users", column: "updated_by_id"
  add_foreign_key "sessions", "branches", column: ["current_company_id", "current_branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "sessions", "companies", column: "current_company_id"
  add_foreign_key "sessions", "users"
  add_foreign_key "sessions", "users", column: "revoked_by_id"
  add_foreign_key "settlements", "cities"
  add_foreign_key "settlements", "postal_codes"
  add_foreign_key "settlements", "settlement_types"
  add_foreign_key "social_profiles", "branches", column: ["company_id", "owner_branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "social_profiles", "companies"
  add_foreign_key "social_profiles", "social_networks"
  add_foreign_key "special_closures", "branches"
  add_foreign_key "special_closures", "branches", column: ["company_id", "branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "special_closures", "companies"
  add_foreign_key "translations", "languages"
  add_foreign_key "translations", "translation_namespaces"
  add_foreign_key "units_of_measure", "measurement_categories"
  add_foreign_key "user_profiles", "countries"
  add_foreign_key "user_profiles", "users"
  add_foreign_key "user_settings", "branches", column: ["preferred_company_id", "preferred_branch_id"], primary_key: ["company_id", "id"]
  add_foreign_key "user_settings", "companies", column: "preferred_company_id"
  add_foreign_key "user_settings", "languages"
  add_foreign_key "user_settings", "time_zones"
  add_foreign_key "user_settings", "users"
end
