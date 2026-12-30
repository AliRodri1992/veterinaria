# Personal information is not a clinic contact or an employment record.
class UserProfile < ApplicationRecord
  include PersonalRecord
  include ContactChannels

  belongs_to :country, optional: true
  has_one_attached :avatar
  normalizes :first_name, :middle_name, :last_name, :second_last_name, :display_name, with: lambda { |name|
    name.squish.presence
  }
  validates :first_name, :last_name, presence: true
  validates :first_name, :middle_name, :last_name, :second_last_name, length: { maximum: 100 }, allow_nil: true
  validates :display_name, length: { maximum: 150 }, allow_nil: true
  validates :bio, length: { maximum: 1000 }, allow_nil: true
  validates :birth_date, comparison: { less_than: -> { Date.current } }, allow_nil: true
  validate :valid_avatar, if: -> { avatar.attached? && attachment_changes.key?('avatar') }

  def full_name
    [first_name, middle_name, last_name, second_last_name].compact.join(' ')
  end

  def short_name
    [first_name, last_name].join(' ')
  end

  def preferred_name
    display_name || short_name
  end

  def initials
    first_name.first.upcase + last_name.first.upcase
  end

  def age(today = Date.current)
    return unless birth_date

    years = today.year - birth_date.year
    birth_date.advance(years: years) > today ? years - 1 : years
  end

  def primary_phone
    phones.active.find_by(is_primary: true)
  end

  def primary_address(type = :business)
    addresses.find_by(is_primary: true, address_type: type)
  end

  def self.detect_image(source)
    io = source.is_a?(Hash) ? source.fetch(:io) : source
    Marcel::MimeType.for(io)
  end

  private

  def valid_avatar
    max = IdentityPolicy.limit(:avatar_megabytes).megabytes
    return if avatar.byte_size <= max && %w[image/jpeg image/png image/webp].include?(image_type)

    errors.add(:avatar, :invalid)
  end

  def image_type
    source = attachment_changes.fetch('avatar').attachable
    blob = avatar.blob
    return self.class.detect_image(source) unless blob.persisted?

    Marcel::MimeType.for(blob.download_chunk(0...4096))
  end
end
