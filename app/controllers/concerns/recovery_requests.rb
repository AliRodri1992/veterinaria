# Keep the destination out of URLs and give every address the same retry window.
module RecoveryRequests
  extend ActiveSupport::Concern

  RETRY_SECONDS = 60

  def recovery_sent
    return redirect_to forgot_password_path unless recent_request?

    @retry_seconds = retry_seconds
  end

  def resend
    return redirect_to forgot_password_path unless recent_request?

    deliver_recovery(session[:recovery_email]) if retry_seconds.zero?
    redirect_to recovery_sent_path, status: :see_other
  end

  private

  def deliver_recovery(email)
    session[:recovery_email] = email
    session[:recovery_at] = Time.current.to_i
    user = User.identified_by(email).first
    AccountLinkJob.enqueue(user, user.pending? ? :verification : :recovery) if user
  end

  def retry_seconds
    [session[:recovery_at].to_i + RETRY_SECONDS - Time.current.to_i, 0].max
  end

  def recent_request?
    session[:recovery_at].to_i > IdentityPolicy.limit(:reset_minutes).minutes.ago.to_i
  end
end
