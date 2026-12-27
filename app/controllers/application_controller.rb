# Provides Pundit authorization helpers and browser compatibility checks for web requests.
class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :require_membership
  after_action :verify_authorized
  after_action :verify_policy_scoped, if: :collection_action?
  rescue_from Pundit::NotAuthorizedError, with: :forbid_access

  def self.public_actions(*actions)
    skip_before_action :require_membership, only: actions
    skip_after_action :verify_authorized, :verify_policy_scoped, only: actions
  end

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  attr_reader :pundit_user

  def require_membership
    @pundit_user = Current.access
    head :unauthorized unless pundit_user.is_a?(BranchAccess)
  end

  def collection_action?
    %w[index search export].include?(action_name)
  end

  def forbid_access
    head :forbidden
  end
end
