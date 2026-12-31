module Access
  # Immutable portal selection with optional clinic identifiers.
  Context = Data.define(:portal, :company_id, :branch_id) do
    def attributes(prefix)
      to_h.transform_keys { |key| "#{prefix}_#{key}" }
    end

    def empty?
      to_h.values.compact.empty?
    end
  end
end
