# Shared entry points for views and Lookbook previews.
module UiHelper
  def ui_icon(name)
    render Ui::IconComponent.new(name)
  end

  def ui_button(label, **)
    render Ui::ButtonComponent.new(label, **)
  end

  def ui_action_link(label, path, **)
    link_to label, path, class: Ui::ButtonComponent.styles(**)
  end

  def auth_preview_panel(title_id, &)
    actions = %w[turbo:before-cache@document->sign-in#reset turbo:before-cache@document->account-preview#reset
                 input->account-preview#edit keydown.enter->account-preview#enter]
    data = { controller: 'sign-in account-preview', action: actions.join(' ') }
    tag.section(class: 'pc-sign-in', aria: { labelledby: title_id }, data: data, &)
  end

  def auth_field(scope, kind)
    render Auth::FieldComponent.new(scope, kind)
  end

  def auth_action(label)
    ui_button(label, size: :lg, class: 'w-100', disabled: !Rails.env.local?,
                     data: { action: 'account-preview#advance' })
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
