# Classification shared by settlements.
class SettlementType < ApplicationRecord
  has_many :settlements, dependent: :restrict_with_error

  validates :code, :name, presence: true
  validates :code, uniqueness: true
  validates :code, format: { with: /\A[a-z][a-z0-9_]*\z/ }
end
