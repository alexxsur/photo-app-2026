require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  setup do
    @original_stripe_api_key = Stripe.api_key
    Stripe.api_key = "sk_test_local"
  end

  teardown do
    Stripe.api_key = @original_stripe_api_key
  end

  test "guest can access the home page and sign in" do
    get root_path

    assert_response :success
    assert_select "a[href='#{new_user_session_path}']", "Sign in"
  end

  test "guest is redirected from account settings to sign in" do
    get edit_user_registration_path

    assert_redirected_to new_user_session_path
  end

  test "registration form uses Bootstrap form styles" do
    get new_user_registration_path

    assert_response :success
    assert_select "input.form-control[name='user[email]']"
    assert_select "input.btn.btn-primary[type='submit']"
  end

  test "registration form uses a browser navigation for Stripe Checkout" do
    get new_user_registration_path

    assert_select "form[action='#{user_registration_path}'][data-turbo='false']"
  end

  test "registration sends a confirmation email with a local URL" do
    ActionMailer::Base.deliveries.clear
    session = checkout_session

    with_stubbed_class_method(Stripe::Checkout::Session, :create, ->(*) { session }) do
      post user_registration_path, params: registration_params
    end

    assert_equal 1, ActionMailer::Base.deliveries.size
    email = ActionMailer::Base.deliveries.last
    assert_equal [ "new-user@example.com" ], email.to
    assert_includes email.body.encoded, "http://localhost:3000/users/confirmation"
  end

  test "registration sends the selected plan to hosted one-time Stripe Checkout" do
    stripe_params = nil
    session = checkout_session
    with_stubbed_class_method(Stripe::Checkout::Session, :create, ->(params) { stripe_params = params; session }) do
      post user_registration_path, params: registration_params(plan: "amaze")
    end

    assert_redirected_to session.url
    assert_equal "payment", stripe_params[:mode]
    assert_equal 2_000, stripe_params.dig(:line_items, 0, :price_data, :unit_amount)
    assert_nil stripe_params.dig(:line_items, 0, :price_data, :recurring)
    assert_nil stripe_params[:subscription_data]
    assert_nil stripe_params[:card]

    payment = User.find_by!(email: "new-user@example.com").payment
    assert_equal "amaze", payment.plan
    assert_equal "pending", payment.status
    assert_equal session.id, payment.stripe_checkout_session_id
  end

  test "registration rejects unknown plans without creating accounts" do
    assert_no_difference "User.count" do
      post user_registration_path, params: registration_params(plan: "free")
    end

    assert_response :unprocessable_content
    assert_select ".alert-danger", /Choose a valid plan/
  end

  test "registration rolls back account creation when Stripe checkout fails" do
    error = Billing::CheckoutSession::ConfigurationError.new("Checkout is unavailable")

    assert_no_difference [ "User.count", "Payment.count" ] do
      with_stubbed_class_method(Stripe::Checkout::Session, :create, ->(*) { raise error }) do
        post user_registration_path, params: registration_params
      end
    end

    assert_response :service_unavailable
    assert_select ".alert-danger", /Checkout is temporarily unavailable/
  end

  test "confirmed user can sign in and open account settings" do
    post user_session_path, params: {
      user: { email: users(:one).email, password: "password" }
    }

    assert_redirected_to root_path
    follow_redirect!
    assert_select "a[href='#{edit_user_registration_path}']", "Edit profile"

    get edit_user_registration_path
    assert_response :success
    assert_select "input.form-control[name='user[email]']"
  end

  test "signed-in user sees a personalized welcome instead of sign-up plans" do
    post user_session_path, params: {
      user: { email: users(:one).email, password: "password" }
    }

    follow_redirect!

    assert_select ".welcome-hero h1", "Welcome back!"
    assert_select ".welcome-hero", /#{Regexp.escape(users(:one).email)}/
    assert_select ".plan-card", count: 0
  end

  test "user with pending payment cannot sign in" do
    users(:one).payment.update!(status: "pending")

    post user_session_path, params: {
      user: { email: users(:one).email, password: "password" }
    }

    assert_redirected_to new_user_session_path
    assert_equal I18n.t("devise.failure.payment_required"), flash[:alert]
  end

  private

  def registration_params(plan: "premium")
    {
      user: {
        plan: plan,
        email: "new-user@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }
  end

  def checkout_session
    Stripe::StripeObject.construct_from(
      {
        id: "cs_test_checkout",
        url: "https://checkout.stripe.com/c/pay/cs_test_checkout"
      }
    )
  end
end
