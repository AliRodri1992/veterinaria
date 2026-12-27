# Reusable PawCare interface elements.
module Ui
  # The overview and the appointment ledger share one ordered set of visits.
  class ClinicOverviewComponent < ViewComponent::Base
    def initialize(data)
      super()
      @rows = data.fetch(:rows)
      @bars = data.fetch(:bars)
      @confirmed = @rows.count { |row| row[3] == 'Confirmada' }
      @metrics = [
        [:paw, 'Pacientes activos', data.fetch(:active), 'En esta clínica'],
        [:calendar, 'Citas de hoy', @rows.size, "#{@confirmed} confirmadas"],
        [:file, 'Hospitalizados', data.fetch(:inpatients), "#{data.fetch(:discharges)} altas previstas"],
        [:grid, 'Consultas semanales', @bars.sum, 'De lunes a domingo']
      ]
    end
  end
end
