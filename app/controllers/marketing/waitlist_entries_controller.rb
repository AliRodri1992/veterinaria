module Marketing
  # Only public marketing fields can be submitted by a visitor.
  class WaitlistEntriesController < ApplicationController
    public_actions :create
    before_action :no_store

    def create
      return head :not_found unless Waitlist::Campaign.open?

      entry = WaitlistEntry.new(params.expect(waitlist_entry: %i[full_name email clinic branches plan phone]))
      success = register(entry)
      render Marketing::WaitlistFormComponent.new(entry:, success:, notice: Waitlist::Campaign.notice),
             layout: false, content_type: 'text/html', status: success ? :ok : :unprocessable_content
    end

    private

    def register(entry)
      Waitlist::Register.call(entry, params.permit(:consent, :website)) do |saved|
        WaitlistMailer.receipt(saved).deliver_later
      end
    end
  end
end
