# Stores one localized value per namespace and key.
class Translation < ApplicationRecord
  belongs_to :translation_namespace
  belongs_to :language

  validates :key, :value, presence: true
  validates :key, uniqueness: { scope: %i[translation_namespace_id language_id] }
  validates :key, format: { with: /\A[a-z][a-z0-9_]*(?:\.[a-z][a-z0-9_]*)*\z/ }
end
