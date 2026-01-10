class AddPrivateToRooms < ActiveRecord::Migration[8.1]
  def change
    add_column :rooms, :private, :boolean
  end
end
