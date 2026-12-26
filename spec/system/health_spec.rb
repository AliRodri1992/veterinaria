require "rails_helper"

RSpec.describe "Health page", type: :system do
  it "renders the healthy Rails response in Chrome", js: true do
    visit rails_health_check_path
    expect(page).to have_css("body[style*='green']", visible: :all)
  end
end
