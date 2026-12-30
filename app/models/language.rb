# Supported locale for catalog entries.
class Language < ApplicationRecord
  has_many :user_settings, dependent: :restrict_with_error
  has_many :company_settings, dependent: :restrict_with_error
  has_many :branch_settings, dependent: :restrict_with_error

  has_many :translations, dependent: :restrict_with_error
  has_many :countries, dependent: :restrict_with_error

  validates :code, :name, :native_name, presence: true
  validates :code, uniqueness: true
  validates :code, format: { with: /\A[a-z]{2,3}(?:-[A-Z]{2})?\z/ }
end
