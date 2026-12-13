module Billing
  class CheckoutSession
    class ConfigurationError < StandardError; end

    def initialize(payment)
      @payment = payment
      @plan = PaymentPlan.find(payment.plan)
    end

    def create
      raise ConfigurationError, "Stripe secret key is not configured" if Stripe.api_key.blank?
      raise ConfigurationError, "Subscription plan is invalid" unless @plan
      if Rails.env.development? && !Stripe.api_key.start_with?("sk_test_")
        raise ConfigurationError, "Development requires a Stripe test secret key"
      end

      urls = Rails.application.routes.url_helpers
      url_options = Rails.application.config.action_mailer.default_url_options
      host_options = {
        host: url_options.fetch(:host),
        protocol: Rails.env.production? ? "https" : "http"
      }
      host_options[:port] = url_options[:port] if url_options[:port]
      if Rails.env.production? && host_options[:host] == "example.com"
        raise ConfigurationError, "Production APP_HOST is not configured"
      end

      session = Stripe::Checkout::Session.create(
        mode: "payment",
        line_items: [
          {
            price_data: {
              currency: "usd",
              product_data: { name: @plan.name },
              unit_amount: @plan.amount_cents
            },
            quantity: 1
          }
        ],
        success_url: urls.payment_success_url(**host_options),
        cancel_url: "#{urls.payment_cancel_url(**host_options)}?session_id={CHECKOUT_SESSION_ID}",
        client_reference_id: @payment.user_id.to_s,
        customer_email: @payment.email,
        metadata: { payment_id: @payment.id.to_s, plan: @plan.key }
      )

      raise ConfigurationError, "Stripe did not return a Checkout URL" if session.url.blank?

      session
    end
  end
end
