class AddRoomTypeToChatRooms < ActiveRecord::Migration[7.1]
  def change
    add_column :chat_rooms, :room_type, :integer, null: false, default: 0
    add_index :chat_rooms, :room_type

    reversible do |dir|
      dir.up do
        execute <<~SQL
          UPDATE chat_rooms
          SET members_count = (
            SELECT COUNT(*) FROM entries
            WHERE entries.chat_room_id = chat_rooms.id
          );
        SQL

        execute <<~SQL
          UPDATE chat_rooms SET room_type = 1 WHERE members_count <> 2;
        SQL

        execute <<~SQL
          UPDATE chat_rooms SET name = NULL WHERE room_type = 0;
        SQL
      end
    end
  end
end
