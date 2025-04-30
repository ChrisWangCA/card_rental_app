class Transaction < ApplicationRecord
  # After each transaction, check if the balance is still positive
  after_create :check_balance_after_transaction

  # Calculate total balance based on rent income and replacement costs
  def self.total_balance
    5.0 + where(transaction_type: "rent").sum(:amount) - where(transaction_type: "card_replacement").sum(:amount)
  end

  private

  # Crash the system if balance drops below zero
  def check_balance_after_transaction
    if Transaction.total_balance < 0
      puts "💥 System Error! Balance below 0: #{Transaction.total_balance}"
      exit(1)
    end
  end
end
