require_relative 'seed_progress'

# Resolve natural keys in dependency order. Existing rows retain local edits.
catalogs = %w[locales money_and_time measurements geography social_networks authorization]
catalogs << 'development_super_admin' if Rails.env.development? && ENV['DEVELOPMENT_SUPERADMIN_PASSWORD'].present?
SeedProgress.run(catalogs)
