class AddLastMessageReadAtToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :last_message_read_at, :datetime
  end
end
