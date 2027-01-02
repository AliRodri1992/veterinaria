# Validate links for display and let AccountLinks recheck them under lock on submission.
module AccountConfirmations
  PURPOSES = { 'verification' => :verification, 'recovery' => :recovery, 'email_change' => :email_change }.freeze

  private

  def finish_confirmation
    session.delete(:recovery_email)
    session.delete(:recovery_at)
    notice = recovery? ? t('identity.password.changed') : t('identity.confirmed')
    redirect_to login_path, notice:
  end

  def prepare_confirmation
    response.set_header('Referrer-Policy', 'no-referrer')
    @purpose = purpose
    token = params[:token]
    @token = token
    invalid_request unless usable_link?(token)
  end

  def usable_link?(token)
    purpose && token.is_a?(String) && Authentication::AccountLinks.new(purpose).usable?(token)
  end

  def purpose
    PURPOSES[params[:purpose]]
  end

  def recovery?
    purpose == :recovery
  end

  def link_credentials
    return { current_password: params.expect(:current_password) } if purpose == :verification
    return {} if purpose == :email_change

    { password: params.expect(:password), confirmation: params.expect(:password_confirmation) }
  end

  def invalid_request
    render :invalid_link, status: :unprocessable_content
  end
end
