# Locality within an administrative division.
class City < ApplicationRecord
  has_many :addresses, dependent: :restrict_with_error

  belongs_to :administrative_division
  belongs_to :time_zone
  has_many :settlements, dependent: :restrict_with_error

  validates :administrative_division_id, comparison: { equal_to: :administrative_division_id_in_database }, on: :update
  validates :name, presence: true
  validates :name, uniqueness: { scope: :administrative_division_id }
end
