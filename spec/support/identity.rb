RSpec.shared_context 'with an identity' do
  let(:secret) { 'A test phrase for the clinic!' }
  let(:account) { register_identity }
  let(:verification) { Authentication::AccountLinks.new(:verification) }

  def register_identity(email = 'Anna@example.org')
    profile = UserProfile.new(first_name: ' Ana ', last_name: 'López')
    User.create!(email:, user_profile: profile, password: secret, password_confirmation: secret)
  end

  def activate_identity
    verification.consume(verification.issue(account), current_password: secret)
    account.reload
  end

  def login_as_identity(**options)
    Authentication::SignIn.new(email: account.email, password: secret, **options).call
  end
end
