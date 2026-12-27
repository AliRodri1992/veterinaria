require 'rails_helper'

RSpec.describe Ui::ButtonComponent, type: :component do
  it 'disables duplicate submissions while busy' do
    render_inline(described_class.new('Guardar', type: 'submit', loading: true))
    expect(page).to have_css('button[type=submit][aria-busy=true][disabled]', text: 'Guardar')
  end

  it 'renders the supplied label safely alongside an SVG symbol' do
    render_inline(described_class.new('<b>Eliminar</b>', family: :danger, variant: :outline, icon: :trash))
    expect(page).to have_css('button.pc-danger.pc-outline svg[aria-hidden=true] use[href$="#trash"]')
    expect(page).to have_button('<b>Eliminar</b>')
  end

  it 'rejects unknown styles' do
    expect { described_class.new('Crear', family: :missing) }.to raise_error(ArgumentError)
  end
end
