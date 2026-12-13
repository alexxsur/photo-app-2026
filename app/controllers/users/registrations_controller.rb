class Users::RegistrationsController < Devise::RegistrationsController
  def new
    @payment_plan = PaymentPlan.find(params[:plan])
    super
  end

  def create
    self.resource = build_resource(sign_up_params)
    @payment_plan = PaymentPlan.find(params.dig(:user, :plan))

    unless @payment_plan
      resource.errors.add(:base, "Choose a valid plan.")
      clean_up_passwords resource
      set_minimum_password_length
      return render :new, status: :unprocessable_content
    end

    session = nil
    resource.class.transaction do
      resource.save!
      payment = resource.create_payment!(
        email: resource.email,
        plan: @payment_plan.key,
        status: "pending"
      )
      session = Billing::CheckoutSession.new(payment).create
      payment.update!(stripe_checkout_session_id: session.id)
    end

    redirect_to session.url, allow_other_host: true
  rescue ActiveRecord::RecordInvalid => error
    self.resource = error.record if error.record.is_a?(User)
    resource.errors.add(:base, "We could not prepare your payment. Please try again.") unless error.record.is_a?(User)
    clean_up_passwords resource
    set_minimum_password_length
    render :new, status: :unprocessable_content
  rescue Stripe::StripeError, Billing::CheckoutSession::ConfigurationError => error
    Rails.logger.error("Stripe Checkout could not be started (#{error.class})")
    resource.errors.add(:base, "Checkout is temporarily unavailable. Please try again later.")
    clean_up_passwords resource
    set_minimum_password_length
    render :new, status: :service_unavailable
  end

  private

  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end
