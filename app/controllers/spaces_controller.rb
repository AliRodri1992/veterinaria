# Limit workspace choices to grants of the signed-in user.
class SpacesController < IdentityController
  layout 'authentication'

  def portals
    options = directory.portals
    return redirect_to account_path if options.empty?

    render locals: { portals: options }
  end

  def companies
    options = directory.companies
    raise Pundit::NotAuthorizedError if options.empty?

    render locals: { companies: options }
  end

  def branches
    company = selected_company
    render locals: { company:, branches: directory.branches(company.id) }
  end

  def update
    context = selection
    Access::Switcher.new(Current.session).call(context, version: params.expect(:version),
                                                        remember: params[:remember] == '1')
    redirect_to Access::Resolver::DASHBOARDS.fetch(context.portal), status: :see_other
  end

  def forget
    current_user.user_setting.clear_context
    redirect_to account_path, status: :see_other
  end

  private

  def directory
    Access::Directory.new(current_user.id)
  end

  def selected_company
    directory.companies.find_by!(public_id: params.expect(:company))
  end

  def selection
    portal = params.expect(:portal)
    return Access::Context.new(portal, nil, nil) unless portal == 'app'

    company_id = selected_company.id
    branch = directory.branches(company_id).find_by!(public_id: params.expect(:branch))
    Access::Context.new(portal, company_id, branch.id)
  end
end
