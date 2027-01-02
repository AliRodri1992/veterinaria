module Authentication
  # Check signature, purpose, version and account state under the same row lock.
  class AccountLinks
    def initialize(purpose)
      @purpose = purpose
      @user = nil
    end

    def issue(user, email: nil)
      @user = user
      @user.with_lock do
        next unless eligible?

        @user.update!(changes(email))
        @user.generate_token_for(@purpose)
      end
    end

    def usable?(token)
      @user = User.find_by_token_for(@purpose, token)
      @user && eligible?
    end

    def consume(token, **credentials)
      User.transaction do
        @user = User.lock.find_by_token_for(@purpose, token)
        next unless @user && eligible? && verified_request?(credentials)

        apply(credentials)
        @user
      end
    end

    private

    def verified_request?(credentials)
      @purpose != :verification || @user.valid_password?(credentials.fetch(:current_password))
    end

    def eligible?
      @purpose == :verification ? @user.pending? : @user.active?
    end

    def changes(email)
      now = Time.current
      if @purpose == :recovery
        { password_reset_sent_at: now, password_reset_version: @user.password_reset_version + 1 }
      else
        { verification_sent_at: now, verification_version: @user.verification_version + 1, pending_email: email }
      end
    end

    def apply(credentials)
      now = Time.current
      case @purpose
      when :verification
        @user.update!(email_verified_at: now, status: :active, verification_version: @user.verification_version + 1)
      when :email_change
        @user.update!(email: @user.pending_email, pending_email: nil, email_verified_at: now)
      when :recovery
        @user.replace_password(credentials.fetch(:password), credentials.fetch(:confirmation), reason: :password_reset)
      end
    end
  end
end
