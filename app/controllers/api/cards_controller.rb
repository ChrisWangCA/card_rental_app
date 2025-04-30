module Api
  class CardsController < ApplicationController
    def show
      client = current_client

      # Block banned clients from getting new cards
      if client.banned
        render json: { error: "You are banned" }, status: 403
        return 
      end

      # Pick a random available card
      card = Card.where(status: "available").order("RANDOM()").first

      if card
        # Mark the card as rented and set rental time
        card.update(status: "rented", rented_at: Time.now, client_id: client.id)
        render json: { suit: card.suit, card: card.card }
      else
        # No more cards available
        render json: { error: "No available cards" }, status: 404
      end
    end

    def update
      # Find the rented card the client is trying to return
      suit = params[:suit]
      card_value = params[:card]

      card = Card.find_by(suit: suit, card: card_value, status: "rented")

      # If card is invalid or already returned
      unless card
        render json: { error: "Invalid card or card already available" }, status: :conflict
        return
      end

      # Calculate rental time in minutes
      rented_minutes = ((Time.now - card.rented_at) / 60).ceil
      rent_cost = rented_minutes * 0.01

      # Record the rent transaction
      Transaction.create!(transaction_type: "rent", amount: rent_cost)

      # Mark the card as available again
      card.update(status: "available", rented_at: nil)

      # Return success message with rent amount
      render json: { message: "Card returned successfully", rent: "#{rent_cost.round(2)} dollars" }
    end

    private

    # Simulate a current client (always the first client)
    def current_client
      Client.first_or_create!(banned: false)
    end
  end
end
