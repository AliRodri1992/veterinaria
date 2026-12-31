# Access checks use the live session, including when a previously rendered form is submitted.
class RolesController < IdentityController
  layout 'authentication'
  before_action :use_authorization
  rescue_from ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique, ActiveRecord::StaleObjectError,
              with: :invalid_role

  def index
    authorize Role
    render_catalog(Role.new(scope_type: :company), :ok)
  end

  def create
    authorize Role
    editor.create(params.permit(:code, :name, :description, :scope_type).to_h.symbolize_keys)
    redirect_to roles_path, status: :see_other
  end

  def update
    role = policy_scope(Role).find_by!(public_id: params.expect(:id))
    authorize role
    keys = params.permit(keys: []).fetch(:keys, [])
    editor.update(role, keys:, version: params.expect(:lock_version), status: params.expect(:status))
    redirect_to roles_path, status: :see_other
  end

  private

  def render_catalog(draft, status)
    render :index, status:, locals: { roles: policy_scope(Role).order(:position, :code), draft: }
  end

  def editor
    Authorization::RoleEditor.new(Current.session, params.expect(:version))
  end

  def use_authorization
    @pundit_user = Current.authorization
    pundit_reset!
  end

  def invalid_role(exception)
    if action_name == 'create' && exception.is_a?(ActiveRecord::RecordInvalid) && policy(Role).index?
      render_catalog(exception.record, :unprocessable_content)
    else
      redirect_to roles_path, alert: t('roles.invalid'), status: :see_other
    end
  end
end
