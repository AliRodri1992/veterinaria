module Authentication
  # Optional offline SHA-256 list supplements the bundled common-password checks.
  class PasswordPolicy
    COMMON = %w[password12345678 1234567890123456 12345678901234567890 qwertyuiopasdfghjkl iloveyou123456789
                passwordpassword contraseñasegura administrador123].freeze

    def self.blocked?(candidate)
      candidate.match?(/\A(.{1,8})\1{2,}\z/m) || COMMON.include?(candidate.downcase) ||
        compromised?(candidate)
    end

    def self.compromised?(candidate)
      path = ENV.fetch('COMPROMISED_PASSWORDS_FILE', nil)
      return false if path.blank?

      digest = Digest::SHA256.hexdigest(candidate)
      File.foreach(path).any? { |line| line.strip.casecmp?(digest) }
    end
  end
end
