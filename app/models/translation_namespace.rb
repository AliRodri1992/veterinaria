# Groups translation keys by business domain.
class TranslationNamespace < ApplicationRecord
  has_many :translations, dependent: :restrict_with_error

  validates :code, :name, presence: true
  validates :code, uniqueness: true
  validates :code, format: { with: /\A[a-z][a-z0-9_]*\z/ }
end
