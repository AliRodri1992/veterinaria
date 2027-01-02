# The same campaign gate controls every placement and the public endpoint.
module WaitlistHelper
  def access_button(label, plan: nil, **)
    return unless Waitlist::Campaign.open?

    data = { action: 'waitlist#open', waitlist_plan_param: plan }
    ui_button(label, data:, aria: { haspopup: 'dialog' }, **)
  end

  def waitlist_column(field)
    class_names('col-12', 'col-sm-5' => field == :branches, 'col-sm-7' => field == :plan)
  end

  def waitlist_form
    render Marketing::WaitlistFormComponent.new(entry: WaitlistEntry.new, notice: Waitlist::Campaign.notice)
  end

  def self.manage_waitlist?
    Current.session && Current.authorization.allowed?('waitlist.manage')
  end

  def self.waitlist_metrics(counts)
    [[:mail, 'Solicitudes', counts.values.sum], [:calendar, 'Invitaciones pendientes', counts.fetch('invited', 0)],
     [:check, 'Accesos habilitados', counts.fetch('enabled', 0)], [:building, 'Clientes', counts.fetch('converted', 0)]]
  end

  def self.waitlist_states(keys = WaitlistEntry::STATES.keys)
    WaitlistEntry::STATES.slice(*keys).invert
  end

  def self.plan_names
    Marketing::PlansComponent::NAMES
  end
end
