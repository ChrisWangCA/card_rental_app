require 'test_helper'
require 'rake'

class CardsTasksTest < ActiveSupport::TestCase
  setup do
    # Load all tasks so i can invoke them
    Rails.application.load_tasks
    # Ensure tasks can be re-invoked in each test
    Rake::Task['cards:mark_lost'].reenable
    Rake::Task['cards:restock_lost'].reenable
    # Clean database before each test
    Card.delete_all
    Client.delete_all
    Transaction.delete_all
  end

  test 'mark_lost marks overdue cards and bans client' do
    client = Client.create!(banned: false)
    Card.create!(suit: 'spade', card: '2', status: 'rented', rented_at: 20.minutes.ago, client: client)

    assert_equal 1, Card.where(status: 'rented').count

    Rake::Task['cards:mark_lost'].invoke

    assert_equal 0, Card.where(status: 'rented').count
    assert_equal 1, Card.where(status: 'lost').count
    assert client.reload.banned, 'Client should be banned after overdue'
  end

  test 'restock_lost restocks lost cards and records transaction' do
    Card.create!(suit: 'heart', card: '3', status: 'lost')

    assert_equal 1, Card.where(status: 'lost').count

    Rake::Task['cards:restock_lost'].invoke

    assert_equal 0, Card.where(status: 'lost').count
    assert_equal 1, Card.where(status: 'available').count
    assert_equal 0.5, Transaction.where(transaction_type: 'card_replacement').sum(:amount)
  end
end
