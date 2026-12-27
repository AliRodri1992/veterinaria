# Models with a nullable deleted_at column can opt into reversible deletion.
module SoftDeletable
  extend ActiveSupport::Concern

  included do
    acts_as_paranoid column: :deleted_at, delete_all_enabled: true
  end
end
