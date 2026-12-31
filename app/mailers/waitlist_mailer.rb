# Use the configured application host and never send stale invitation links.
class WaitlistMailer < ApplicationMailer
  default from: -> { ENV.fetch('MAIL_FROM', 'accounts@example.org') }

  def receipt(entry)
    mail(to: entry.email, subject: t('waitlist.receipt'),
         body: 'Recibimos tu solicitud de acceso anticipado. No se ha creado una cuenta ni una suscripción.')
  end

  def invite(entry, version)
    return unless entry.pending_invite?(version)

    url = early_access_url(token: entry.generate_token_for(:invitation))
    mail(to: entry.email, subject: t('waitlist.invite'),
         body: "Explora la vista previa con datos ficticios. Este enlace es personal y vence en 7 días.\n#{url}")
  end
end
