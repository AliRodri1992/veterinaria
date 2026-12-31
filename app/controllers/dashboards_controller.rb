# Enforce both the route and the live session grant before rendering a workspace.
class DashboardsController < IdentityController
  def show
    area = request.path_parameters.fetch(:area)
    raise Pundit::NotAuthorizedError unless Current.session.permits_dashboard?(area)

    load_context
    Rails.env.local? ? render(layout: area) : render(:workspace, layout: 'authentication')
  end

  private

  def load_context
    Current.instance.load_workspace
    Current.access = branch_access if Current.portal == 'app'
  end

  def branch_access
    BranchAccess.new(user_id: current_user.id, company_id: Current.company.id, branch_id: Current.branch.id,
                     role: Current.authorization.roles.filter_map(&:system_code))
  end
end
