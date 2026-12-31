# Validate a stored selection against current grants.
module PortalContext
  extend ActiveSupport::Concern

  def directory
    Access::Directory.new(user_id)
  end

  def authorized_context?
    directory.allows?(access_context, partial: is_a?(UserSetting))
  end

  private

  def check_context
    errors.add(:base, :invalid) unless authorized_context?
  end
end
