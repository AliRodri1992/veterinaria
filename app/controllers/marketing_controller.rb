# Commercial pages for veterinary practices.
class MarketingController < ApplicationController
  public_actions :home, :pricing

  layout 'marketing'

  def home; end

  def pricing
    redirect_to root_path(anchor: 'planes')
  end
end
