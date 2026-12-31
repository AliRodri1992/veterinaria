require 'csv'
require 'caxlsx'

module Waitlist
  # Write untrusted cells as text in both spreadsheet formats.
  class Report
    HEADINGS = %w[Fecha Nombre Veterinaria Correo Teléfono Sucursales Plan Estado].freeze

    def self.csv(entries)
      file = CSV.new(+'', force_quotes: true)
      file << HEADINGS
      entries.each { |entry| file << clean_row(entry) }
      file.string
    end

    def self.clean_row(entry)
      entry.report_row.map { |cell| clean(cell) }
    end

    def self.xlsx(entries)
      package = Axlsx::Package.new
      populate(package.workbook.add_worksheet(name: 'Solicitudes'), entries)
      package.to_stream.read
    end

    def self.populate(sheet, entries)
      sheet.add_row HEADINGS
      entries.each { |entry| sheet.add_row entry.report_row, types: :string, escape_formulas: true }
    end

    def self.clean(cell)
      value = cell.to_s
      value.match?(/\A[[:space:]]*[=+@-]/) ? "'#{value}" : value
    end
  end
end
