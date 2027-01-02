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

  def ui_form(data: {}, html: {}, **options, &)
    controller = token_list('validation', data[:controller])
    action = token_list('input->validation#clear', data[:action])
    classes = class_names('row row-cols-1 g-0', options[:class], html[:class])
    form_with(**options, html: html.merge(class: classes, novalidate: true), data: data.merge(controller:, action:), &)
  end

  def ui_field(record, attribute, **, &)
    render(Ui::FormFieldComponent.for_record(record, attribute, **), &)
  end

  def account_form(url, &)
    actions = 'pagehide@window->sign-in#reset turbo:before-cache@document->sign-in#reset'
    actions += ' submit->sign-in#submit input->sign-in#update keyup->sign-in#caps keydown->sign-in#caps'
    data = { controller: 'sign-in', action: actions, turbo: false }
    ui_form(url:, method: :post, class: 'pc-sign-in', data:, &)
  end

  attr_reader :identity_form, :languages

  def auth_field(scope, kind, &)
    label = Authentication::Form.human_attribute_name(kind)
    value = identity_form&.value_for(kind)
    error = identity_form&.message_for(scope, kind)
    feedback = Auth::FieldComponent::Feedback.new(kind, label, value, error, Authentication::Form::MAXIMUM_LENGTHS[kind])
    render(Auth::FieldComponent.new(scope, feedback), &)
  end

  def auth_action(label)
    ui_button(label, type: :submit, size: :lg, class: 'w-100', data: { busy: t('identity.submitting') })
  end

  def auth_languages(action, **options)
    destination = options.merge(action:, only_path: true)
    content_for :auth_tools, render(Auth::LanguageSelectorComponent.new(languages, destination))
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
