suits = ["spade", "heart", "club", "diamond"]
cards = (2..13).map(&:to_s) + ["a"]

suits.each do |suit|
  cards.each do |card|
    Card.create!(suit: suit, card: card, status: "available")
  end
end

# Add the joker
Card.create!(suit: nil, card: "joker", status: "available")
