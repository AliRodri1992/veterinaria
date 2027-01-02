module Ui
  # One label, control and accessible Bootstrap message per field.
  class FormFieldComponent < ViewComponent::Base
    renders_one :guidance

    def self.for_record(record, attribute, **)
      label = record.class.human_attribute_name(attribute)
      error = record.errors.full_messages_for(attribute).first
      new(label:, error:, **)
    end

    def initialize(id:, label:, error: nil, required: nil)
      super()
      @id = id
      @label = label
      @error = error
      @required = required
    end

    def input_options(base: 'form-control')
      { id: @id, class: class_names(base, 'is-invalid': @error),
        aria: { required: @required, invalid: @error.present?, describedby: ("#{@id}-error" if @error) } }
    end
  end
end
