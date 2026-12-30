module Authentication
  # Persist attempts even on failure. Callers expose only a generic denial.
  class SignIn
    def initialize(email:, password:, **metadata)
      @email = email.strip.downcase
      @password = password
      @user = nil
      @metadata = metadata.slice(:ip_address, :user_agent, :request_id, :remember)
    end

    def call
      User.transaction do
        @user = User.with_deleted.identified_by(@email).lock.first
        authenticate
      end
    end

    private

    def authenticate
      return unknown unless @user
      return reject(:blocked, :account_locked) if @user.locked?
      return invalid unless @user.valid_password?(@password)
      return reject(:blocked, denial_reason) unless @user.active? && @user.kept?

      accept
    end

    def unknown
      BCrypt::Password.create(SecureRandom.hex, cost: BCrypt::Engine.cost)
      reject(:failed, :unknown_account)
    end

    def denial_reason
      return :account_deleted if @user.deleted?
      return :unverified_email if @user.pending?

      @user.suspended? ? :account_suspended : :account_inactive
    end

    def invalid
      @user.record_failure unless @user.deleted?
      reject(:failed, :invalid_credentials)
    end

    def reject(result, reason)
      record(result, failure_reason: reason)
      nil
    end

    def accept
      @user.update!(failed_login_attempts: 0, failed_login_window_started_at: nil, locked_until: nil,
                    last_login_at: Time.current)
      session, token = Sessions.issue(@user, remember: @metadata.fetch(:remember, false),
                                             **@metadata.except(:request_id, :remember))
      record(:successful, session:)
      [session, token]
    end

    def record(result, **attributes)
      data = @metadata.except(:remember).merge(attributes)
      LoginAttempt.create!(**data, result:, user: @user,
                                   identifier_digest: LoginAttempt.fingerprint(@email))
    end
  end
end
