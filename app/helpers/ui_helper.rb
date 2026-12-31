# Shared entry points for views and Lookbook previews.
module UiHelper
  def ui_icon(name)
    render Ui::IconComponent.new(name)
  end

  def market_icon(name)
    tag.span(ui_icon(name), class: 'pc-market-icon')
  end

  def ui_button(label, **)
    render Ui::ButtonComponent.new(label, **)
  end

  def ui_action_link(label, path, **)
    link_to label, path, class: Ui::ButtonComponent.styles(**)
  end

  def account_form(url, &)
    actions = 'input->validation#clear pagehide@window->sign-in#reset turbo:before-cache@document->sign-in#reset'
    data = { controller: 'sign-in validation', action: actions, turbo: false }
    form_with(url:, method: :post, class: 'pc-sign-in', html: { novalidate: true }, data:, &)
  end

  attr_reader :identity_form

  def auth_field(scope, kind)
    label = Authentication::Form.human_attribute_name(kind)
    value = identity_form&.value_for(kind)
    error = identity_form&.message_for(scope, kind)
    render Auth::FieldComponent.new(scope, kind, label:, value:, error:)
  end

  def validation_options(id, error, base: 'form-control')
    { id:, class: class_names(base, 'is-invalid': error),
      aria: { required: true, invalid: error.present?, describedby: ("#{id}-error" if error) } }
  end

  def field_feedback(id, message)
    tag.div(message, id: "#{id}-error", class: 'invalid-feedback', role: 'alert') if message
  end

  def auth_action(label)
    ui_button(label, type: :submit, size: :lg, class: 'w-100')
  end

  def theme_switch
    button_tag(type: 'button', class: 'pc-switch', aria: { label: t('application.theme') },
               data: { theme_target: 'toggle', action: 'theme#switch' }) do
      safe_join([ui_icon(:moon), ui_icon(:sun)])
    end
  end

  def companions_image
    image_tag 'pawcare/companions.svg', alt: '', width: 500, height: 350
  end

  def brand_link(subtitle: nil)
    link_to root_path, class: 'pc-brand' do
      name = t('application.name')
      label = subtitle ? safe_join(['PawCare', tag.b('Vet'), tag.small(subtitle)]) : name
      safe_join([image_tag('pawcare/logo.svg', alt: '', width: 42, height: 38), tag.span(label)])
    end
  end
end
