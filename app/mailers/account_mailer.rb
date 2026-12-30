# The URL host comes from the environment, never the inbound HTTP Host header.
class AccountMailer < ApplicationMailer
  DESTINATIONS = { email_change: :pending_email, verification: :email, recovery: :email }.freeze
  SUBJECTS = { verification: 'Verifica tu cuenta', recovery: 'Restablece tu contraseña',
               email_change: 'Confirma el cambio de correo' }.freeze

  def link(user, purpose)
    destination = user.public_send(DESTINATIONS.fetch(purpose))
    url = confirm_account_url(purpose:, token: user.generate_token_for(purpose))
    mail(to: destination, from: ENV.fetch('MAIL_FROM', 'accounts@example.org'), subject: SUBJECTS.fetch(purpose),
         body: "PawCare Vet\n\nAbre el enlace para continuar.\n#{url}\n\nSi no lo solicitaste, ignora este correo.")
  end
end
