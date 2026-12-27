# Resolve natural keys in dependency order. Existing rows retain local edits.
ApplicationRecord.transaction do
  %w[locales money_and_time measurements geography].each do |catalog|
    load Rails.root.join("db/seeds/#{catalog}.rb")
  end
end
