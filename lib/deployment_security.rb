# Production and staging share the same HTTP boundary.
module DeploymentSecurity
  LABEL = /[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?/i
  HOST = /\A#{LABEL}(?:\.#{LABEL})*\z/

  def self.hosts(value)
    names = value.split(',', -1).map(&:strip).uniq
    return names if names.any? && names.all? { |name| name.size <= 253 && HOST.match?(name) }

    raise ArgumentError, 'ALLOWED_HOSTS must contain exact hostnames without schemes, ports or wildcards'
  end

  def self.apply(config, value)
    config.hosts = hosts(value)
    config.force_ssl = true
    config.ssl_options = { hsts: { expires: 1.year, subdomains: false } }
    config.session_store :cookie_store, key: '_veterinaria_session', secure: true, httponly: true, same_site: :lax
    config.action_mailer.default_url_options = { host: config.hosts.first, protocol: 'https' }
  end
end
