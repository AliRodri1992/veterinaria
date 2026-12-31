module RequestLimits
  # Keep mutation limits separate from GETs that render forms.
  RULES = {
    'jobs' => [%r{\A/jobs(?:[/.]|\z)}, 60, 1.minute],
    'login' => [%r{\A/login(?:[/.]|\z)}, 10, 1.minute],
    'registration' => [%r{\A/register(?:[/.]|\z)}, 5, 1.hour],
    'waitlist' => [%r{\A/waitlist(?:[/.]|\z)}, 5, 15.minutes],
    'passwords' => [%r{\A/passwords(?:[/.]|\z)}, 5, 15.minutes],
    'credentials' => [%r{\A/account/(?:email|password)(?:[/.]|\z)}, 5, 15.minutes],
    'otp' => [%r{\A/otp(?:[/.]|\z)}, 5, 10.minutes],
    'uploads' => [%r{\A/(?:uploads|rails/active_storage/direct_uploads)(?:[/.]|\z)}, 20, 1.minute],
    'exports' => [%r{\A/reports/exports(?:[/.]|\z)}, 5, 1.minute]
  }.freeze

  def self.client(request)
    request.env['action_dispatch.remote_ip'].to_s.presence || request.ip
  end

  def self.match?(request, name, pattern)
    return false unless pattern.match?(request.path_info)

    %w[jobs exports].include?(name) || request.post?
  end

  def self.store
    url = Rails.env.test? ? ENV.fetch('THROTTLE_TEST_REDIS_URL', nil) : ENV.fetch('REDIS_URL', nil)
    return ActiveSupport::Cache::RedisCacheStore.new(url: url) if url.present?
    raise ArgumentError, 'REDIS_URL is required for rate limits' unless Rails.env.local?

    ActiveSupport::Cache::MemoryStore.new
  end
end
