class AddLocationToClients < ActiveRecord::Migration[8.1]
  def change
    add_column :clients, :latitude, :decimal, precision: 10, scale: 7
    add_column :clients, :longitude, :decimal, precision: 10, scale: 7
    add_column :clients, :location_accuracy, :integer
    add_column :clients, :located_at, :datetime
  end
end
