class CreateCards < ActiveRecord::Migration[8.0]
  def change
    create_table :cards do |t|
      t.string :suit
      t.string :card
      t.string :status
      t.integer :client_id
      t.datetime :rented_at

      t.timestamps
    end
  end
end
