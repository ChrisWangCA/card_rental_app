# lib/tasks/cards.rake

namespace :cards do
  desc "Mark overdue rented cards as lost and ban the client"
  task mark_lost: :environment do
    # Find all cards rented more than 15 minutes ago
    overdue_relation = Card.where(status: "rented")
                           .where("rented_at < ?", 15.minutes.ago)

    # Count before updatingreflect the pre update number
    overdue_count = overdue_relation.count

    overdue_relation.find_each do |card|
      # Mark this card as lost
      card.update!(status: "lost")
      # Ban the client who held it
      card.client&.update!(banned: true)
    end

    puts "Marked #{overdue_count} cards as lost"
  end

  desc "Restock all lost cards and record replacement cost"
  task restock_lost: :environment do
    lost_relation = Card.where(status: "lost")
    lost_count = lost_relation.count

    lost_relation.find_each do |card|
      # Charge business 0.5 for replacement
      Transaction.create!(transaction_type: "card_replacement", amount: 0.5)
      # Reset card to available state
      card.update!(status: "available", rented_at: nil, client_id: nil)
    end

    puts "Restocked #{lost_count} lost cards"
  end
end
