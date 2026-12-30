require 'rails_helper'
require_relative '../../support/identity'

RSpec.describe Authentication::SignIn do
  include_context 'with an identity'

  it 'consumes only the newest verification link once', :aggregate_failures do
    old = verification.issue(account)
    current = verification.issue(account)
    expect(verification.consume(old)).to be_nil
    expect(verification.consume(current, current_password: 'wrong')).to be_nil
    expect(verification.consume(current, current_password: secret)).to be_active
    expect(verification.consume(current)).to be_nil
    expect(verification.issue(account)).to be_nil
  end

  it 'rejects expired and cross-purpose links' do
    token = verification.issue(account)
    expect(Authentication::AccountLinks.new(:recovery).consume(token)).to be_nil
    Timecop.travel(25.hours.from_now) { expect(verification.consume(token)).to be_nil }
  end

  it 'records generic denials without copying credentials', :aggregate_failures do
    expect(login_as_identity(email: 'unknown@example.org')).to be_nil
    attempt = LoginAttempt.last
    expect(attempt).to be_readonly
    expect(attempt.identifier_digest).to eq(LoginAttempt.fingerprint(' Unknown@example.org '))
    expect(attempt).to be_failure_reason_unknown_account
    expect(login_as_identity).to be_nil
    expect(LoginAttempt.last).to be_failure_reason_unverified_email
  end

  it 'blocks the account temporarily and resets the failure window', :aggregate_failures do
    activate_identity
    5.times { login_as_identity(password: 'wrong') }
    expect(account.reload).to be_locked
    expect(login_as_identity).to be_nil
    expect(LoginAttempt.last).to be_blocked
    Timecop.travel(16.minutes.from_now)
    login_as_identity(password: 'bad')
    expect(account.reload.failed_login_attempts).to eq(1)
    expect(login_as_identity).to be_present
    expect(account.reload.failed_login_attempts).to eq(0)
  end

  it 'stores only a digest, correlates the event and refreshes inactivity', :aggregate_failures do
    activate_identity
    session, token = login_as_identity(ip_address: '::1')
    expect(session).to be_recent
    expect(session.token_digest).not_to eq(token)
    expect(session.login_attempt).to be_successful
    expect(Authentication::Sessions.resume('wrong')).to be_nil
    Timecop.travel(6.minutes.from_now)
    expect(Authentication::Sessions.resume(token).idle_expires_at).to be > session.idle_expires_at
    expect(session.state(at: session.idle_expires_at)).to eq(:idle_expired)
    expect(session.state(at: session.expires_at)).to eq(:expired)
  end

  it 'caps concurrent sessions and supports logout everywhere', :aggregate_failures do
    activate_identity
    first, token = login_as_identity(remember: true)
    expect(first.expires_at).to be > 29.days.from_now
    5.times { login_as_identity }
    expect(first.reload.state).to eq(:revoked)
    expect(first).to be_revocation_reason_session_limit
    expect(Authentication::Sessions.resume(token)).to be_nil
    account.revoke_sessions(:logout_all, actor: account)
    expect(account.sessions.live).to be_empty
    expect(first).to be_readonly
  end

  it 'rejects suspended, inactive and retired accounts', :aggregate_failures do
    activate_identity
    session, = login_as_identity
    account.reload.update!(status: :suspended, suspension_reason: 'Review')
    expect(session.reload).to be_revocation_reason_account_suspended
    expect(login_as_identity).to be_nil
    account.inactive!
    expect(login_as_identity).to be_nil
    account.destroy!
    expect(login_as_identity).to be_nil
    expect(LoginAttempt.last).to be_failure_reason_account_deleted
  end

  it 'rotates passwords and invalidates outstanding links', :aggregate_failures do
    activate_identity
    session, = login_as_identity
    recovery = Authentication::AccountLinks.new(:recovery)
    token = recovery.issue(account)
    credentials = { password: 'A second longer password', confirmation: 'A second longer password' }
    expect(recovery.consume(token, **credentials)).to eq(account)
    expect(recovery.consume(token, **credentials)).to be_nil
    expect(session.reload).to be_revocation_reason_password_reset
    expect(account.password_histories.last).to be_password_reset
  end

  it 'preserves the current address until a confirmed change' do
    activate_identity
    change = Authentication::AccountLinks.new(:email_change)
    token = change.issue(account, email: 'new@example.org')
    expect(account.email).to eq('anna@example.org')
    expect(change.consume(token).email).to eq('new@example.org')
  end

  it 'purges expired records without removing live sessions' do
    activate_identity
    session, = login_as_identity
    Timecop.travel(92.days.from_now)
    current, = login_as_identity
    IdentityRetentionJob.perform_now
    expect(Session.exists?(session.id)).to be(false)
    expect(current.reload.login_attempt).to be_successful
  end
end
