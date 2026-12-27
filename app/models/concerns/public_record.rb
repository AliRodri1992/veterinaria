# Stable identifiers for URLs. PostgreSQL generates the UUID.
module PublicRecord
  extend ActiveSupport::Concern

  included do
    attr_readonly :public_id
    validates :public_id, uniqueness: true, allow_nil: true
  end
end
