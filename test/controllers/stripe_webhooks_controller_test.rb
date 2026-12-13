require "test_helper"

class StripeWebhooksControllerTest < ActionDispatch::IntegrationTest
  StripeEventData = Struct.new(:object)
  StripeEvent = Struct.new(:type, :data)

  setup do
    @original_webhook_secret = ENV["STRIPE_WEBHOOK_SECRET"]
    ENV["STRIPE_WEBHOOK_SECRET"] = "whsec_test"
  end

  teardown do
    ENV["STRIPE_WEBHOOK_SECRET"] = @original_webhook_secret
  end

  test "verified paid checkout webhook activates the payment" do
    payment = payments(:one)
    payment.update!(status: "pending")
    session = StripeSession.new(payment.stripe_checkout_session_id, payment.user_id.to_s, "complete", nil, "paid")
    event = StripeEvent.new("checkout.session.completed", StripeEventData.new(session))

    with_stubbed_class_method(Stripe::Webhook, :construct_event, ->(*) { event }) do
      post stripe_webhooks_path, params: "signed payload", headers: { "Stripe-Signature" => "valid" }
    end

    assert_response :ok
    assert_equal "active", payment.reload.status
  end

  test "checkout completion does not activate an unpaid session" do
    payment = payments(:one)
    payment.update!(status: "pending")
    session = StripeSession.new(payment.stripe_checkout_session_id, payment.user_id.to_s, "complete", nil, "unpaid")
    event = StripeEvent.new("checkout.session.completed", StripeEventData.new(session))

    with_stubbed_class_method(Stripe::Webhook, :construct_event, ->(*) { event }) do
      post stripe_webhooks_path, params: "signed payload", headers: { "Stripe-Signature" => "valid" }
    end

    assert_response :ok
    assert_equal "pending", payment.reload.status
  end

  test "asks Stripe to retry a paid event when its payment record is not found" do
    session = StripeSession.new("cs_missing", "999999", "complete", nil, "paid")
    event = StripeEvent.new("checkout.session.completed", StripeEventData.new(session))

    with_stubbed_class_method(Stripe::Webhook, :construct_event, ->(*) { event }) do
      post stripe_webhooks_path, params: "signed payload", headers: { "Stripe-Signature" => "valid" }
    end

    assert_response :service_unavailable
  end

  test "rejects invalid webhook signatures" do
    error = Stripe::SignatureVerificationError.new("Invalid signature", "invalid")

    with_stubbed_class_method(Stripe::Webhook, :construct_event, ->(*) { raise error }) do
      post stripe_webhooks_path, params: "untrusted payload", headers: { "Stripe-Signature" => "invalid" }
    end

    assert_response :bad_request
    assert_equal "active", payments(:one).reload.status
  end

  StripeSession = Struct.new(:id, :client_reference_id, :status, :url, :payment_status)
end
