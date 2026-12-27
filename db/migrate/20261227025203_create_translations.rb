class CreateTranslations < ActiveRecord::Migration[8.1]
  def change
    create_table :translations do |t|
      t.references :translation_namespace, null: false, foreign_key: true, index: false
      t.references :language, null: false, foreign_key: true
      t.string :key, null: false
      t.text :value, null: false
      t.timestamps

      t.index %i[translation_namespace_id language_id key], unique: true, name: 'unique_translation_identity'
    end
  end
end
