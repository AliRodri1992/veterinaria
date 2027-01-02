module Auth
  # Use only the route and explicit parameters supplied by the current form.
  class LanguageSelectorComponent < ViewComponent::Base
    FLAGS = { 'es-MX' => 'mx', 'en' => 'us' }.freeze

    def initialize(languages, destination)
      super()
      @languages = languages
      @destination = destination
    end

    private

    def language_path(code)
      helpers.url_for(@destination.merge(locale: code))
    end
  end
end
