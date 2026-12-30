# Country with its default language and currency.
class Country < ApplicationRecord
  has_many :user_profiles, dependent: :restrict_with_error
  has_many :companies, dependent: :restrict_with_error
  has_many :branches, dependent: :restrict_with_error
  has_many :phones, dependent: :restrict_with_error
  has_many :addresses, dependent: :restrict_with_error

  belongs_to :language
  belongs_to :currency
  has_many :administrative_divisions, dependent: :restrict_with_error
  has_many :postal_codes, dependent: :restrict_with_error

  validates :code, comparison: { equal_to: :code_in_database }, on: :update
  validates :code, :alpha3, :name, :calling_code, presence: true
  validates :code, uniqueness: true
  validates :code, format: { with: /\A[A-Z]{2}\z/ }
  validates :alpha3, uniqueness: true, format: { with: /\A[A-Z]{3}\z/ }
  validates :calling_code, format: { with: /\A\+[1-9]\d{0,2}\z/ }
end
