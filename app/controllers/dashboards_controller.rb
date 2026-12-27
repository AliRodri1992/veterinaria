# Local-only visual examples. The route, never a query parameter, selects the layout.
class DashboardsController < ApplicationController
  public_actions :show if Rails.env.local?

  def show
    area = request.path_parameters.fetch(:area)
    render layout: area
  end
end
