require "test_helper"

class PaymentTest < ActiveSupport::TestCase
  test "active reflects whether the one-time payment is confirmed" do
    payment = payments(:one)

    assert payment.active?

    payment.update!(status: "pending")

    refute payment.active?
  end

  test "rejects unknown payment plans and statuses" do
    payment = payments(:one)
    payment.plan = "free"
    payment.status = "invalid"

    refute payment.valid?
    assert_includes payment.errors.attribute_names, :plan
    assert_includes payment.errors.attribute_names, :status
  end
end
