# Entry pages do not collect credentials until identity services are available.
class AuthenticationController < ApplicationController
  public_actions :login, :register, :forgot_password

  layout 'authentication'

  def login; end

  def forgot_password; end

  def register; end
end
