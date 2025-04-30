module Api
  class AdminController < ApplicationController
    def stock
      # Count available, rented, and lost cards
      available = Card.where(status: "available").count
      rented = Card.where(status: "rented").count
      lost = Card.where(status: "lost").count

      render json: {
        available_cards: available,
        rented_cards: rented,
        lost_cards: lost
      }
    end

    def finances
      # Calculate current balance
      total_rent = Transaction.where(transaction_type: "rent").sum(:amount)
      total_replacement = Transaction.where(transaction_type: "card_replacement").sum(:amount)
      balance = 5.00 + total_rent - total_replacement

      # Calculate pending rent from rented cards
      pending_rent = Card.where(status: "rented").sum do |card|
        minutes = ((Time.now - card.rented_at) / 60).ceil
        minutes * 0.01
      end

      # Calculate pending replacement cost from lost cards
      pending_replacement = Card.where(status: "lost").count * 0.5

      # List all recent transactions from the last 3 hours
      recent_transactions = Transaction.where("created_at >= ?", 3.hours.ago).map do |t|
        {
          type: t.transaction_type,
          amount: t.amount.round(2),
          created_at: t.created_at
        }
      end

      render json: {
        balance: balance.round(2),
        pending_rent: pending_rent.round(2),
        pending_replacement: pending_replacement.round(2),
        recent_transactions: recent_transactions
      }
    end
  end
end
