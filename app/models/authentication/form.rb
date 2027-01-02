module Authentication
  # Validate submitted fields independently of the existence or status of an account.
  class Form
    include ActiveModel::Model

    MAXIMUM_LENGTHS = { first_name: 100, last_name: 100, email: 254 }.freeze
    MAXIMUM_BYTES = 72
    FIELDS = {
      login: %i[email password], forgot_password: %i[email],
      register: %i[first_name last_name email password password_confirmation],
      verification: %i[current_password], recovery: %i[password password_confirmation], email_change: [],
      change_email: %i[email current_password], change_password: %i[current_password password password_confirmation]
    }.freeze

    attr_reader :context
    attr_accessor(*FIELDS.values.flatten.uniq)

    validate :required_fields
    validates :email, 'valid_email_2/email': true, length: { maximum: MAXIMUM_LENGTHS.fetch(:email) }, allow_blank: true
    validates :first_name, :last_name, length: { maximum: MAXIMUM_LENGTHS.fetch(:first_name) }, allow_blank: true
    validates :password, length: { minimum: IdentityPolicy.limit(:minimum_length) }, confirmation: true,
                         on: %i[register recovery change_password], allow_blank: true
    validate :password_size, on: %i[register recovery change_password]

    def initialize(context, attributes)
      @context = context
      super(attributes.slice(*FIELDS.fetch(context)))
      self.email = email&.strip
    end

    def valid?(validation_context = context)
      super
    end

    def message_for(scope, kind)
      return if kind == :current_password && !context.eql?(scope)

      errors.full_messages_for(kind).first
    end

    def register
      user = User.new(email:, password:, password_confirmation:, user_profile: UserProfile.new(first_name:, last_name:))
      user.save
      user
    rescue ActiveRecord::RecordNotUnique
      user
    end

    def value_for(kind)
      public_send(kind) if %i[email first_name last_name].include?(kind)
    end

    private

    def required_fields
      FIELDS.fetch(context).each do |field|
        errors.add(field, :blank) if public_send(field).blank?
      end
    end

    def password_size
      errors.add(:password, :too_many_bytes) if password.to_s.bytesize > MAXIMUM_BYTES
    end
  end
end
