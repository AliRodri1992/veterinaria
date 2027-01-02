require 'rails_helper'

RSpec.describe Ui::FormFieldComponent, type: :component do
  def render_field(record)
    component = described_class.for_record(record, :name, id: 'role-name', required: true)
    render_inline(component) { |field| ActionController::Base.helpers.tag.input(**field.input_options) }
  end

  it 'reserves space without announcing an empty alert' do
    render_field(Role.new)
    expect(page).to have_css('input + .pc-field-feedback', text: '', visible: :all)
    expect(page).to have_no_css('[role=alert], [aria-describedby]', visible: :all)
  end

  it 'shows the translated full model error and links it to the invalid field', :aggregate_failures do
    role = Role.new
    role.errors.add(:name, :blank)
    render_field(role)
    expect(page).to have_css('label[for=role-name]', text: 'Nombre del rol')
    expect(page).to have_css('input.form-control.is-invalid[aria-invalid=true][aria-describedby=role-name-error]')
    expect(page).to have_css('.pc-field-feedback > #role-name-error.invalid-feedback[role=alert]',
                             exact_text: 'Nombre del rol no puede estar vacío.')
  end

  it 'uses the active locale and omits dangling error references for valid fields' do
    I18n.with_locale(:en) { render_field(Role.new) }
    expect(page).to have_field('Role name')
    expect(page).to have_no_css('.is-invalid, .invalid-feedback, [aria-describedby]')
  end

  it 'escapes feedback and does not mark optional fields as required' do
    render_inline(described_class.new(id: 'optional', label: 'Optional', error: '<script>')) do |field|
      ActionController::Base.helpers.tag.select(**field.input_options(base: 'form-select'))
    end
    expect(page).to have_css('select.form-select.is-invalid:not([aria-required=true])')
    expect(page).to have_css('.invalid-feedback', exact_text: '<script>')
  end
end
