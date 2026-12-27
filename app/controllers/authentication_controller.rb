# Entry pages do not collect credentials until identity services are available.
class AuthenticationController < ApplicationController
  layout 'authentication'

  def login; end

  def register; end
end
