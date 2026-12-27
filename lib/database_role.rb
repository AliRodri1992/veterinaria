# Runtime workers must use a dedicated role, separate from the migration owner.
module DatabaseRole
  PRIVILEGED = <<~SQL.squish.freeze
    SELECT rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls
      OR has_database_privilege(current_database(), 'CREATE')
      OR has_schema_privilege('public', 'CREATE')
      OR EXISTS (SELECT 1 FROM pg_auth_members WHERE member = r.oid)
      OR EXISTS (SELECT 1 FROM pg_class WHERE relowner = r.oid AND relnamespace = 'public'::regnamespace)
    FROM pg_roles AS r WHERE rolname = current_user
  SQL

  def self.verify!(connection)
    return if connection.select_value(PRIVILEGED) == false

    raise 'Unsafe PostgreSQL runtime role. Use a dedicated login with data privileges only.'
  end

  def self.verify_all!
    ActiveRecord::Base.configurations.configs_for(env_name: Rails.env).each do |database|
      ActiveRecord::Base.establish_connection(database)
      ActiveRecord::Base.connection_pool.with_connection { |connection| verify!(connection) }
    end
  end
end
