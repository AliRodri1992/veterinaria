require 'active_support/benchmark'

# Keep progress visible in Docker when the Rails logger writes only to a file.
module SeedProgress
  def self.log(message, level: Logger::INFO)
    line = "[semillas][#{Rails.env}] #{message}"
    logger = Rails.logger
    logger.add(level, line)
    return if logger.level <= level && ActiveSupport::Logger.logger_outputs_to?(logger, $stdout)

    $stdout.puts(line)
    $stdout.flush
  end

  def self.run(catalogs)
    log('Iniciando carga')
    ApplicationRecord.transaction do
      catalogs.each_with_index do |catalog, index|
        load_catalog(catalog, "[#{index + 1}/#{catalogs.size}] #{catalog}.rb")
      end
    end
    log('Carga completada')
  end

  def self.load_catalog(catalog, label)
    log("#{label} Iniciando")
    elapsed = ActiveSupport::Benchmark.realtime(:millisecond) { load Rails.root.join("db/seeds/#{catalog}.rb") }
    log("#{label} Procesado en #{elapsed} ms")
  rescue StandardError => e
    log("Error en #{label} (#{e.class}). Carga interrumpida.", level: Logger::ERROR)
    raise
  end
  private_class_method :load_catalog
end
