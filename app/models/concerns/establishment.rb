# Shared company and branch identity and contact channels.
module Establishment
  extend ActiveSupport::Concern
  include Reachable
  include SoftDeletable
  include PublicRecord

  included do
    belongs_to :country
    has_one_attached :logo
    has_many :contacts, as: :contactable, inverse_of: :contactable, dependent: :restrict_with_error
    has_many :social_profiles, as: :socialable, inverse_of: :socialable, dependent: :restrict_with_error
    has_many :holidays, dependent: :restrict_with_error
    enum :status, { inactive: 0, active: 1, suspended: 2, pending: 3 }, validate: true
    normalizes :code, with: ->(code) { code.strip.upcase }
    validates :code, :name, presence: true
    validates :code, format: { with: /\A[A-Z0-9_-]{1,30}\z/ }
    validates :website, format: { with: %r{\Ahttps://[^/\s]+\S*\z} }, allow_blank: true
  end
end
