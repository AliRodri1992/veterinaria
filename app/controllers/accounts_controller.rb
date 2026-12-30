# Personal account management is scoped to the authenticated session, not BranchAccess.
class AccountsController < ApplicationController
  skip_before_action :require_membership
  before_action :no_store, :authenticate_identity
  before_action :reauthenticate, only: %i[change_email change_password]
  layout 'authentication'
  rescue_from ActiveRecord::RecordInvalid, with: :invalid_change

  def show
    @sessions = current_user.sessions.live.order(last_activity_at: :desc)
  end

  def logout
    Current.session.revoke(:logout)
    forget_session
  end

  def revoke
    record = current_user.sessions.live.find_by!(public_id: params.expect(:id))
    record.revoke(:logout, actor: current_user)
    record == Current.session ? forget_session : redirect_to(account_path)
  end

  def revoke_all
    current_user.revoke_sessions(:logout_all, actor: current_user)
    forget_session
  end

  def change_password
    current_user.replace_password(params.expect(:password), params.expect(:password_confirmation))
    forget_session
  end

  def change_email
    AccountLinkJob.enqueue(current_user, :email_change, email: params.expect(:email))
    redirect_to account_path, notice: t('identity.email_change')
  end

  private

  def authenticate_identity
    identity = Authentication::Sessions.resume(cookies.encrypted[:identity])
    return redirect_to login_path unless identity

    Current.session = identity

    @pundit_user = identity.user
    authorize current_user, :manage?
  end

  def current_user
    pundit_user
  end

  def reauthenticate
    invalid_change unless current_user.valid_password?(params.expect(:current_password))
  end

  def forget_session
    cookies.delete(:identity)
    reset_session
    redirect_to login_path
  end

  def invalid_change
    redirect_to account_path, alert: t('identity.review')
  end
end
