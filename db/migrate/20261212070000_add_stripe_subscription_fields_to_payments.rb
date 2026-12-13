# frozen_string_literal: true

class AddStripeSubscriptionFieldsToPayments < ActiveRecord::Migration[8.1]
  def change
    add_column :payments, :plan, :string, null: false, default: "premium"
    add_column :payments, :status, :string, null: false, default: "pending"
    add_column :payments, :stripe_checkout_session_id, :string
    add_column :payments, :stripe_subscription_id, :string
    add_column :payments, :stripe_customer_id, :string

    add_index :payments, :user_id, unique: true
    add_index :payments, :stripe_checkout_session_id, unique: true
    add_index :payments, :stripe_subscription_id, unique: true
    add_foreign_key :payments, :users
  end
end
