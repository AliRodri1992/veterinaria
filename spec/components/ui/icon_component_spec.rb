require 'rails_helper'

RSpec.describe Ui::IconComponent, type: :component do
  it 'rejects symbols outside the PawCare sprite' do
    expect { described_class.new(:unknown) }.to raise_error(ArgumentError, 'Unknown icon')
  end
end
