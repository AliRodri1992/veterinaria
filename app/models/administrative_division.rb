# Country subdivision with an optional parent in the same country.
class AdministrativeDivision < ApplicationRecord
  has_many :addresses, dependent: :restrict_with_error

  belongs_to :country
  belongs_to :parent, class_name: 'AdministrativeDivision', optional: true, inverse_of: :children
  has_many :cities, dependent: :restrict_with_error
  has_many :children, class_name: 'AdministrativeDivision', foreign_key: :parent_id,
                      inverse_of: :parent, dependent: :restrict_with_error

  validates :country_id, comparison: { equal_to: :country_id_in_database }, on: :update
  validates :code, :name, :kind, presence: true
  validates :code, uniqueness: { scope: :country_id }
  validate :valid_hierarchy

  private

  def valid_hierarchy
    return unless parent

    errors.add(:parent, :invalid) if parent.country_id != country_id || circular_parent?
  end

  def circular_parent?
    ancestor = parent
    visited = Set.new([self])
    while ancestor
      return true unless visited.add?(ancestor)

      ancestor = ancestor.parent
    end
    false
  end
end
