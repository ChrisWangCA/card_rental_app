class CreateClients < ActiveRecord::Migration[8.0]
  def change
    create_table :clients do |t|
      t.boolean :banned

      t.timestamps
    end
  end
end
