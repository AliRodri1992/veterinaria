module Access
  # Apply an authorized selection under a session lock.
  class Switcher
    def initialize(record)
      @record = record
    end

    def call(context, version: @record.context_version, **options)
      @record.with_lock do
        authorize_context(context, version)
        @record.update!(context.attributes(:current))
        @record.user.user_setting.update!(context.attributes(:preferred)) if options[:remember]
      end
      Rails.logger.info("Access context changed session=#{@record.public_id} portal=#{context.portal}")
    end

    private

    def authorize_context(context, version)
      allowed = @record.state == :active && @record.context_version.eql?(version) &&
                !context.empty? && @record.directory.allows?(context)
      raise Pundit::NotAuthorizedError unless allowed
    end
  end
end
