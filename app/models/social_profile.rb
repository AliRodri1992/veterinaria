# Public profiles are opt-in and must use an approved network host.
class SocialProfile < ApplicationRecord
  include OwnedRecord

  owned_by :socialable, types: %w[Company Branch]
  belongs_to :social_network
  enum :status, { inactive: 0, active: 1 }, validate: true
  validates :username, length: { maximum: 150 }, allow_nil: true
  validates :url, length: { maximum: 2048 }, allow_nil: true
  validates :label, length: { maximum: 100 }, allow_nil: true
  validates :url, presence: true
  validates :social_network_id, uniqueness: { scope: %i[company_id socialable_type socialable_id],
                                              conditions: -> { kept } }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :network_url, if: :social_network

  scope :published, -> { active.where(is_public: true, social_network: SocialNetwork.active) }

  private

  def network_url
    errors.add(:social_network, :invalid) unless social_network.active?
    errors.add(:url, :invalid) unless social_network.accepts_url?(url)
  end
end
