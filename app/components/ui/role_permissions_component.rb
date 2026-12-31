module Ui
  # Render read-only templates and editable role switches with one shared layout.
  class RolePermissionsComponent < ViewComponent::Base
    def initialize(role:, choices:, editable:, version:)
      super()
      @role = role
      @choices = choices
      @editable = editable
      @version = version
    end
  end
end
