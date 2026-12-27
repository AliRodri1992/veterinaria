# Serves as the abstract parent for models that use the primary database connection.
class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class
end
