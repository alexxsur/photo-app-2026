class PaymentsController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[success cancel retry_checkout]

  def success
  end

  def cancel
    @stripe_session = Stripe::Checkout::Session.retrieve(params.require(:session_id))
    @payment = payment_for(@stripe_session)

    redirect_to payment_success_path if @payment.active?
  rescue ActiveRecord::RecordNotFound, ActionController::ParameterMissing
    head :not_found
  rescue Stripe::StripeError => error
    Rails.logger.warn("Stripe Checkout cancellation lookup failed (#{error.class})")
    head :service_unavailable
  end

  def retry_checkout
    stripe_session = Stripe::Checkout::Session.retrieve(params.require(:session_id))
    payment = payment_for(stripe_session)

    return redirect_to payment_success_path if payment.active?
    return redirect_to stripe_session.url, allow_other_host: true if stripe_session.status == "open" && stripe_session.url.present?

    replacement_session = Billing::CheckoutSession.new(payment).create
    payment.update!(stripe_checkout_session_id: replacement_session.id)
    redirect_to replacement_session.url, allow_other_host: true
  rescue ActiveRecord::RecordNotFound, ActionController::ParameterMissing
    head :not_found
  rescue Stripe::StripeError, Billing::CheckoutSession::ConfigurationError => error
    Rails.logger.error("Stripe Checkout retry failed (#{error.class})")
    redirect_to root_path, alert: "Checkout is temporarily unavailable. Please try again later."
  end

  private

  def payment_for(stripe_session)
    Payment.find_by!(
      stripe_checkout_session_id: stripe_session.id,
      user_id: stripe_session.client_reference_id
    )
  end
end
