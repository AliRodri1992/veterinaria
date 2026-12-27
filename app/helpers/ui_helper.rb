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

  def theme_switch
    button_tag(type: 'button', class: 'pc-switch', aria: { label: t('application.theme') },
               data: { theme_target: 'toggle', action: 'theme#switch' }) do
      safe_join([ui_icon(:moon), ui_icon(:sun)])
    end
  end

  def brand_link
    link_to root_path, class: 'pc-brand' do
      safe_join([image_tag('pawcare/logo.svg', alt: '', width: 42, height: 38), tag.span(t('application.name'))])
    end
  end
end
