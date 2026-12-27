MiniMagick.configure { |config| config.timeout = 15 }

WickedPdf.configure do |config|
  config.exe_path = ENV['WKHTMLTOPDF_PATH'] if ENV['WKHTMLTOPDF_PATH'].present?
  config.encoding = 'UTF-8'
  config.disable_javascript = true
  config.disable_local_file_access = true
end
