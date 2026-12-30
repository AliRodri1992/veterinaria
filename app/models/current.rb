# Populated only from a verified server-side membership by the identity layer.
class Current < ActiveSupport::CurrentAttributes
  attribute :access, :session
end
