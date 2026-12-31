# Personal account management is scoped to the authenticated session, not BranchAccess.
class AccountsController < IdentityController
  include IdentityForms

  before_action :reauthenticate, only: %i[change_email change_password]
  layout 'authentication'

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
  rescue ActiveRecord::RecordInvalid
    invalid_change
  end

  def change_email
    AccountLinkJob.enqueue(current_user, :email_change, email: params.expect(:email))
    redirect_to account_path, notice: t('identity.email_change')
  end

  private

  def reauthenticate
    return render_account unless valid_form?(action_name.to_sym)
    return if current_user.valid_password?(identity_form.current_password)

    identity_form.errors.add(:current_password, :incorrect)
    render_account
  end

  def render_account
    show
    render_form(:show)
  end

  def forget_session
    cookies.delete(:identity)
    reset_session
    redirect_to login_path
  end

  def invalid_change
    identity_form.errors.add(:password, :unsafe)
    render_account
  end
end
