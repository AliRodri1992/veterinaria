# Scope a guest's language preference to authentication requests.
module AuthenticationLocale
  extend ActiveSupport::Concern

  included do
    around_action :with_authentication_locale
  end

  private

  def with_authentication_locale(&)
    @languages = Language.active.order(:native_name).pluck(:code, :native_name).to_h
    requested = request.query_parameters['locale']
    session[:auth_locale] = requested if @languages.key?(requested)
    I18n.with_locale(authentication_locale, &)
  end

  def authentication_locale
    current = I18n.locale
    choices = [session[:auth_locale], current.to_s, I18n.default_locale.to_s]
    choices.find { |code| @languages.key?(code) } || @languages.keys.first || current
  end
end
