require 'rails_helper'

RSpec.describe Ui::ClinicOverviewComponent, type: :component do
  let(:clinic) { DashboardsHelper::CLINIC }

  it 'derives weekly and daily totals from the displayed data' do
    render_inline(described_class.new(clinic))
    expect(page).to have_css('.pc-metrics article', text: /Consultas semanales\s*65/)
    expect(page).to have_css('.pc-metrics article', text: /Citas de hoy\s*5\s*3 confirmadas/)
  end

  it 'shows the first three visits in agenda order' do
    render_inline(described_class.new(clinic))
    expect(page.all('.pc-clinic-visit span strong').map(&:text)).to eq(%w[Luna Toby Milo])
  end
end
