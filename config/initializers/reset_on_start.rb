# Only reset DB when running the Rails server in development
if defined?(Rails::Server) && Rails.env.development?
  Rails.application.config.after_initialize do
    # delete all existing records
    Card.delete_all
    Client.delete_all
    Transaction.delete_all

    # run seeds.rb to recreate 53 cards and reset balance
    Rails.application.load_seed

    # print to STDOUT so you see it in `rails server`
    puts "✅ Database reset to initial state on startup"
  end
end
