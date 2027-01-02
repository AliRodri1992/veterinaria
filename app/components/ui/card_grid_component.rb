module Ui
  # Each slot owns its content, while the grid owns the responsive columns.
  class CardGridComponent < ViewComponent::Base
    renders_many :cards
  end
end
