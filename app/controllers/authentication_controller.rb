# Entry pages do not collect credentials until identity services are available.
class AuthenticationController < ApplicationController
  public_actions :login, :register

  layout 'authentication'

  def login; end

  def register; end
end
