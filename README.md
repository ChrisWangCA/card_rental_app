# Card Rental API (Ruby on Rails)

This is a simple JSON-based HTTP API for renting virtual gaming cards.

## 📦 Features

- **Standard deck**: 52 cards + 1 joker, seeded at startup
- **On `rails server` startup (development only)**: DB is wiped and reseeded to \$5.00 balance + 53 cards
- **Rent a card**:
  - `GET /api/card`
  - Banned clients get `403 Forbidden`
- **Return a card**:
  - `PUT /api/card`
  - Rent is 1¢ per minute (rounded up)
  - Returns `409 Conflict` if the card isn’t currently rented
- **Overdue & lost cards**:
  - Cards >15 min overdue are marked `lost`, client banned
  - Lost cards cannot be returned
- **Rake tasks**:
  - `rake cards:mark_lost` — mark overdue cards as lost & ban clients
  - `rake cards:restock_lost` — restock all lost cards & record \$0.50 replacement cost each
- **Balance & crash**:
  - Starts at \$5.00
  - If balance < 0, app exits immediately (checked in `Transaction.after_create`)
- **Admin endpoints**:
  - `GET /api/admin/stock` — counts of available, rented, lost
  - `GET /api/admin/finances` — current balance, pending rent, pending replacement, recent transactions (last 3 h)

## 🚀 Setup & Testing

```bash
bundle install
rails db:create db:migrate db:seed
rails server

# Run high-level tests
rails db:test:prepare
rails test
```
