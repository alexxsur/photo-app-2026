require "test_helper"

class PaymentsControllerTest < ActionDispatch::IntegrationTest
  StripeSession = Struct.new(:id, :client_reference_id, :status, :url)

  setup do
    @original_stripe_api_key = Stripe.api_key
    Stripe.api_key = "sk_test_local"
  end

  teardown do
    Stripe.api_key = @original_stripe_api_key
  end

  test "payment cancellation shows a retry action for the matching payment" do
    payment = payments(:one)
    payment.update!(status: "pending")
    session = StripeSession.new(
      payment.stripe_checkout_session_id,
      payment.user_id.to_s,
      "open",
      "https://checkout.stripe.com/c/pay/cs_test_one"
    )

    with_stubbed_class_method(Stripe::Checkout::Session, :retrieve, ->(*) { session }) do
      get payment_cancel_path(session_id: session.id)
    end

    assert_response :success
    assert_select "form[action='#{retry_checkout_payments_path}'][data-turbo='false']"
    assert_select "input[name='session_id'][value='#{session.id}']"
  end

  test "expired checkout can be replaced without changing the one-time payment plan" do
    payment = payments(:one)
    payment.update!(status: "pending")
    expired_session = StripeSession.new(
      payment.stripe_checkout_session_id,
      payment.user_id.to_s,
      "expired",
      nil
    )
    replacement = Stripe::StripeObject.construct_from(
      {
        id: "cs_test_replacement",
        url: "https://checkout.stripe.com/c/pay/cs_test_replacement"
      }
    )
    checkout_params = nil

    with_stubbed_class_method(Stripe::Checkout::Session, :retrieve, ->(*) { expired_session }) do
      with_stubbed_class_method(
        Stripe::Checkout::Session,
        :create,
        ->(params) { checkout_params = params; replacement }
      ) do
        post retry_checkout_payments_path, params: { session_id: expired_session.id }
      end
    end

    assert_redirected_to replacement.url
    assert_equal 1_000, checkout_params.dig(:line_items, 0, :price_data, :unit_amount)
    assert_equal replacement.id, payment.reload.stripe_checkout_session_id
  end

  test "checkout retry rejects a session that belongs to another account" do
    payment = payments(:one)
    foreign_session = StripeSession.new(
      payment.stripe_checkout_session_id,
      users(:two).id.to_s,
      "open",
      "https://checkout.stripe.com/c/pay/cs_test_one"
    )

    with_stubbed_class_method(Stripe::Checkout::Session, :retrieve, ->(*) { foreign_session }) do
      post retry_checkout_payments_path, params: { session_id: foreign_session.id }
    end

    assert_response :not_found
  end
end
