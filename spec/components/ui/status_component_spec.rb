require 'rails_helper'

RSpec.describe Ui::StatusComponent, type: :component do
  it 'rejects unknown tones' do
    expect { described_class.new('Activo', tone: :unknown) }.to raise_error(ArgumentError, 'Unknown status')
  end
end
