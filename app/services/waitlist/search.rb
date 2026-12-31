module Waitlist
  # Apply identical boundaries to the screen and the downloadable reports.
  class Search
    def self.call(scope, filters)
      rows = scope.where(filters.slice(:status, :plan).compact_blank)
      rows = dates(rows, filters[:from], filters[:to])
      term = filters[:search].to_s.strip
      rows = matching(rows, term) if term.present?
      rows.order(created_at: :desc, id: :desc)
    end

    def self.dates(rows, start_date, end_date)
      rows = rows.where(created_at: day(start_date)..) if start_date.present?
      rows = rows.where(created_at: ...day(end_date).tomorrow) if end_date.present?
      rows
    end

    def self.day(value)
      Date.iso8601(value).in_time_zone
    end

    def self.matching(rows, term)
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(term)}%"
      rows.where('full_name ILIKE :term OR clinic ILIKE :term OR email ILIKE :term', term: pattern)
    end
  end
end
