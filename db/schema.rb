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

ActiveRecord::Schema[8.1].define(version: 2026_12_27_025213) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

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

  create_table "cities", force: :cascade do |t|
    t.bigint "administrative_division_id", null: false
    t.bigint "time_zone_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["administrative_division_id", "name"], name: "index_cities_on_administrative_division_id_and_name", unique: true
    t.index ["time_zone_id"], name: "index_cities_on_time_zone_id"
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

  create_table "languages", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.string "native_name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_languages_on_code", unique: true
  end

  create_table "measurement_categories", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_measurement_categories_on_code", unique: true
  end

  create_table "postal_codes", force: :cascade do |t|
    t.bigint "country_id", null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["country_id", "code"], name: "index_postal_codes_on_country_id_and_code", unique: true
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

  add_foreign_key "administrative_divisions", "administrative_divisions", column: "parent_id"
  add_foreign_key "administrative_divisions", "countries"
  add_foreign_key "cities", "administrative_divisions"
  add_foreign_key "cities", "time_zones"
  add_foreign_key "countries", "currencies"
  add_foreign_key "countries", "languages"
  add_foreign_key "postal_codes", "countries"
  add_foreign_key "settlements", "cities"
  add_foreign_key "settlements", "postal_codes"
  add_foreign_key "settlements", "settlement_types"
  add_foreign_key "translations", "languages"
  add_foreign_key "translations", "translation_namespaces"
  add_foreign_key "units_of_measure", "measurement_categories"
end
