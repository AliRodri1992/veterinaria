# Local-only visual examples. The route, never a query parameter, selects the layout.
class DashboardsController < ApplicationController
  def show
    area = request.path_parameters.fetch(:area)
    render layout: area
  end
end
