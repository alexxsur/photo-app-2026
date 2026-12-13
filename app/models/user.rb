class User < ApplicationRecord
  has_one :payment, dependent: :destroy

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :confirmable

  def active_for_authentication?
    super && payment&.active?
  end

  def inactive_message
    return :payment_required if confirmed? && !payment&.active?

    super
  end
end
