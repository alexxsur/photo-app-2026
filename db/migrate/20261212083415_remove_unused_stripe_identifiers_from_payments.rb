class RemoveUnusedStripeIdentifiersFromPayments < ActiveRecord::Migration[8.1]
  def change
    remove_index :payments, :stripe_subscription_id
    remove_column :payments, :stripe_subscription_id, :string
    remove_column :payments, :stripe_customer_id, :string
  end
end
