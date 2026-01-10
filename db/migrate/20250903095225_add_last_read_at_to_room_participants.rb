class AddLastReadAtToRoomParticipants < ActiveRecord::Migration[8.1]
  def change
    add_column :room_participants, :last_read_at, :datetime
  end
end
