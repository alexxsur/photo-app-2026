class StripeWebhooksController < ActionController::Base
  skip_forgery_protection

  def create
    webhook_secret = Rails.application.credentials.dig(:stripe, :webhook_secret).presence ||
                     ENV["STRIPE_WEBHOOK_SECRET"]
    return head :service_unavailable if webhook_secret.blank?

    event = Stripe::Webhook.construct_event(
      request.raw_post,
      request.headers["Stripe-Signature"],
      webhook_secret
    )

    case event.type
    when "checkout.session.completed", "checkout.session.async_payment_succeeded"
      return head :service_unavailable unless record_checkout_completion(event.data.object)
    end

    head :ok
  rescue JSON::ParserError, Stripe::SignatureVerificationError => error
    Rails.logger.warn("Rejected Stripe webhook (#{error.class})")
    head :bad_request
  end

  private

  def record_checkout_completion(session)
    return true unless session.payment_status == "paid"

    payment = Payment.find_by(stripe_checkout_session_id: session.id)
    unless payment
      Rails.logger.warn("Stripe Checkout completion did not match a payment")
      return false
    end

    payment.update!(status: "active")
    true
  end
end
