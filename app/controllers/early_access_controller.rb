# A separate preview credential never authorizes a real workspace.
class EarlyAccessController < ApplicationController
  public_actions :show, :create
  before_action :no_store
  layout 'authentication'

  def show
    return render(:preview, layout: 'application') if params[:token].blank? && preview?
    return render(:expired, status: :gone) unless invitation&.invited?

    render :show
  end

  def create
    entry = invitation
    return render(:expired, status: :gone) unless entry&.redeem { entry == invitation }

    session[:early_access] = entry.generate_token_for(:preview)
    redirect_to early_access_path, status: :see_other
  end

  private

  def invitation
    WaitlistEntry.find_by_token_for(:invitation, params[:token].to_s)
  end

  def preview?
    WaitlistEntry.find_by_token_for(:preview, session[:early_access].to_s)&.enabled?
  end
end
