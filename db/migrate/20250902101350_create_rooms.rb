class CreateRooms < ActiveRecord::Migration[8.1]
  def change
    create_table :rooms do |t|
      t.string :name
      t.text :description

      t.timestamps null: false
    end
  end
end
