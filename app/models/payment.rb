class Payment < ApplicationRecord
  belongs_to :user

  STATUSES = %w[pending active].freeze

  validates :plan, inclusion: { in: PaymentPlan::CATALOG.keys }
  validates :status, inclusion: { in: STATUSES }

  def active?
    status == "active"
  end
end
