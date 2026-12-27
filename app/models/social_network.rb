# Platform-controlled list of approved profile hosts.
class SocialNetwork < ApplicationRecord
  include PublicRecord
  include SoftDeletable

  DIRECTORY = YAML.safe_load_file(Rails.root.join('config/social_networks.yml')).freeze
  attr_readonly :code
  has_many :social_profiles, dependent: :restrict_with_error
  enum :status, { inactive: 0, active: 1 }, validate: true
  validates :code, length: { maximum: 50 }, allow_nil: true
  validates :name, :icon, length: { maximum: 100 }, allow_nil: true
  validates :base_url, length: { maximum: 500 }, allow_nil: true
  validates :code, uniqueness: true, inclusion: { in: DIRECTORY.keys }
  validates :name, presence: true
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :icon, inclusion: { in: DIRECTORY.keys }, allow_nil: true

  def self.valid_endpoint?(uri)
    uri.is_a?(URI::HTTPS) && uri.host && !uri.userinfo && uri.port == 443
  end

  def accepts_url?(value)
    uri = URI.parse(value.to_s)
    return false unless self.class.valid_endpoint?(uri) && DIRECTORY.key?(code)

    DIRECTORY.fetch(code).drop(1).any? { |domain| [domain, "www.#{domain}"].include?(uri.host.downcase) }
  rescue URI::InvalidURIError
    false
  end
end
