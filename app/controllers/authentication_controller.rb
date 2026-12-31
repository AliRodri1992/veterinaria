# Identity endpoints never create or select a clinic membership.
class AuthenticationController < ApplicationController
  include IdentityForms

  public_actions :login, :register, :forgot_password, :sign_in, :create, :request_link, :confirm, :consume
  layout 'authentication'
  before_action :no_store
  before_action :prepare_confirmation, only: %i[confirm consume]
  before_action :validate_submission, only: %i[create request_link sign_in consume]
  rescue_from ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique, with: :invalid_request

  PURPOSES = { 'verification' => :verification, 'recovery' => :recovery, 'email_change' => :email_change }.freeze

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
    user = User.identified_by(params.expect(:email)).first
    AccountLinkJob.enqueue(user, user.pending? ? :verification : :recovery) if user
    redirect_to login_path, notice: t('identity.sent')
  end

  def sign_in
    session, token = credentials.call
    return redirect_to(login_path, alert: t('identity.invalid')) unless session

    reset_session
    cookies.encrypted[:identity] = cookie_options(session, token)
    redirect_to Access::Resolver.new(session).destination
  end

  def confirm; end

  def consume
    user = Authentication::AccountLinks.new(purpose).consume(params.expect(:token), **link_credentials)
    return invalid_request unless user

    redirect_to login_path, notice: t('identity.confirmed')
  rescue ActiveRecord::RecordInvalid
    purpose == :recovery ? invalid_password(:confirm) : invalid_request
  end

  private

  def prepare_confirmation
    response.set_header('Referrer-Policy', 'no-referrer')
    @purpose = purpose
    @token = params.expect(:token)
  end

  def validate_submission
    template = { create: :register, sign_in: :login, request_link: :forgot_password, consume: :confirm }
               .fetch(action_name.to_sym)
    render_form(template) unless valid_form?(template == :confirm ? purpose : template)
  end

  def purpose
    PURPOSES.fetch(params.expect(:purpose)) { raise ActionController::BadRequest }
  end

  def link_credentials
    return { current_password: params.expect(:current_password) } if purpose == :verification
    return {} unless purpose == :recovery

    { password: params.expect(:password), confirmation: params.expect(:password_confirmation) }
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

  def invalid_request
    redirect_to forgot_password_path, alert: t('identity.expired')
  end
end
