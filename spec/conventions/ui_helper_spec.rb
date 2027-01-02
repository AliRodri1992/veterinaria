require 'rails_helper'

RSpec.describe UiHelper, type: :request do
  def bypasses
    Rails.root.glob('app/{views,components,helpers}/**/*.{erb,rb}').filter_map do |file|
      source = file.read
      source = source.sub(/def ui_form\b.*?^  end/m, '') if file == Rails.root.join('app/helpers/ui_helper.rb')
      next unless source.match?(/\b(?:form_with|form_for|form_tag|tag\.form)\b|<form\b(?!\s+method=["']dialog["'])/i)

      file.relative_path_from(Rails.root).to_s
    end
  end

  it 'uses ui_form for submissions, leaving dialog close buttons alone' do
    files = bypasses
    expect(files).to be_empty, "Use ui_form as documented in docs/formularios.md: #{files.join(', ')}"
  end

  it 'keeps Bootstrap field feedback in the shared component' do
    component = Rails.root.join('app/components/ui/form_field_component.html.erb')
    templates = Rails.root.glob('app/{views,components}/**/*.erb')
    overrides = templates.reject { |file| file == component }.select { |file| file.read.include?('invalid-feedback') }
    expect(overrides).to be_empty
  end

  it 'disables native validation and keeps existing Stimulus actions on account forms' do
    get login_path
    form = Capybara.string(response.body).find('form[novalidate]')
    expect(form['data-controller'].split).to include('validation', 'sign-in')
    expect(form['data-action'].split).to include('input->validation#clear', 'pagehide@window->sign-in#reset')
  end
end
