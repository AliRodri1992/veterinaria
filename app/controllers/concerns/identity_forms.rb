# Re-render the original identity screen and keep model errors local to this request.
module IdentityForms
  extend ActiveSupport::Concern

  private

  attr_reader :identity_form

  def valid_form?(context)
    fields = params.permit(*Authentication::Form::FIELDS.fetch(context)).to_h.symbolize_keys
    @identity_form = Authentication::Form.new(context, fields.transform_values { |value| value if value.is_a?(String) })
    identity_form.valid?
  end

  def invalid_password(template)
    identity_form.errors.add(:password, :unsafe)
    render_form(template)
  end

  def render_form(template)
    render template, status: :unprocessable_content
  end
end
