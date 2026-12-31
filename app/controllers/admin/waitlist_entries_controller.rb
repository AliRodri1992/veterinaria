module Admin
  # Every action checks the live platform permission before reading commercial data.
  class WaitlistEntriesController < IdentityController
    layout 'commercial'
    before_action :check_access
    rescue_from Date::Error, with: :bad_dates
    rescue_from ActiveRecord::StaleObjectError, Waitlist::FollowUp::Invalid, with: :invalid_change

    PAGE_SIZE = 20
    XLSX = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'.freeze

    def index
      page = params[:page].to_i.clamp(1, 1_000_000)
      rows = filtered
      render locals: self.class.pagination(rows, page).merge(filters:, counts: records.group(:status).count)
    end

    def show
      render locals: { entry: selected_entry }
    end

    def update
      entry = selected_entry
      change(entry, Current.session)
      WaitlistMailer.invite(entry, entry.invitation).deliver_later if entry.invited?
      redirect_to admin_waitlist_entry_path(entry.public_id), notice: t('waitlist.saved'), status: :see_other
    end

    def export
      if params[:format] == 'xlsx'
        send_data Waitlist::Report.xlsx(filtered), filename: 'solicitudes.xlsx', type: XLSX
      else
        send_data Waitlist::Report.csv(filtered), filename: 'solicitudes.csv', type: 'text/csv'
      end
    end

    def self.pagination(rows, page)
      total = rows.count
      { entries: rows.offset((page - 1) * PAGE_SIZE).limit(PAGE_SIZE), page:, total:,
        pages: (total.to_f / PAGE_SIZE).ceil }
    end

    private

    def change(entry, identity)
      identity.with_lock do
        check_access
        raise Pundit::NotAuthorizedError unless identity.context_version == params.expect(:context)

        Waitlist::FollowUp.call(entry, params.permit(:status, :note, :version))
      end
    end

    def check_access
      @pundit_user = Current.authorization
      pundit_reset!
      authorize WaitlistEntry
    end

    def records
      policy_scope(WaitlistEntry)
    end

    def selected_entry
      records.find_by!(public_id: params.expect(:id))
    end

    def filters
      params.permit(:search, :from, :to, :plan, :status).to_h.symbolize_keys
    end

    def filtered
      Waitlist::Search.call(records, filters)
    end

    def bad_dates
      redirect_to admin_waitlist_entries_path, alert: t('waitlist.dates')
    end

    def invalid_change
      redirect_to admin_waitlist_entries_path, alert: t('waitlist.invalid'), status: :see_other
    end
  end
end
