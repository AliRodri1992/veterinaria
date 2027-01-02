# Identity endpoints never create or select a clinic membership.
class AuthenticationController < ApplicationController
  include AccountConfirmations
  include AuthenticationLocale
  include IdentityForms
  include RecoveryRequests

  public_actions :login, :register, :forgot_password, :sign_in, :create, :request_link, :confirm, :consume,
                 :recovery_sent, :resend
  layout 'authentication'
  before_action :no_store
  before_action :prepare_confirmation, only: %i[confirm consume]
  before_action :validate_submission, only: %i[create request_link sign_in consume]
  rescue_from ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique, with: :invalid_request

  def login; end

  def forgot_password; end

  def register; end

  def create
    user = identity_form.register
    return invalid_password(:register) if user.errors.include?(:password)

    AccountLinkJob.enqueue(user, :verification) if user.persisted?

    redirect_to login_path, notice: t('identity.sent')
  end

  def request_link
    email = identity_form.email.downcase
    deliver_recovery(email) unless email == session[:recovery_email] && retry_seconds.positive?
    redirect_to recovery_sent_path, status: :see_other
  end

  def sign_in
    session, token = credentials.call
    return deny_login unless session

    reset_session
    cookies.encrypted[:identity] = cookie_options(session, token)
    redirect_to Access::Resolver.new(session).destination
  end

  def confirm; end

  def consume
    user = Authentication::AccountLinks.new(purpose).consume(params.expect(:token), **link_credentials)
    return invalid_request unless user

    finish_confirmation
  rescue ActiveRecord::RecordInvalid
    recovery? ? invalid_password(:confirm) : invalid_request
  end

  private

  def deny_login
    identity_form.errors.add(:base, t('identity.invalid'))
    render_form(:login)
  end

  def validate_submission
    template = { create: :register, sign_in: :login, request_link: :forgot_password, consume: :confirm }
               .fetch(action_name.to_sym)
    render_form(template) unless valid_form?(template == :confirm ? purpose : template)
  end

  def credentials
    Authentication::SignIn.new(email: params.expect(:email), password: params.expect(:password),
                               remember: params[:remember] == '1', ip_address: request.remote_ip,
                               user_agent: request.user_agent.to_s.first(512), request_id: request.request_id.first(64))
  end

  def cookie_options(session, token)
    { value: token, httponly: true, secure: !Rails.env.local? || request.ssl?, same_site: :lax,
      expires: session.cookie_expiration }
  end
end
