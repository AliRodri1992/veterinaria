require_relative 'seed_progress'

# Resolve natural keys in dependency order. Existing rows retain local edits.
SeedProgress.run(%w[locales money_and_time measurements geography social_networks authorization])
