class MessagesController < ApplicationController
  before_action :require_user
  before_action :set_room
  
  def create
    # First, check if user is a participant
    unless @room.can_access?(current_user)
      # If not a participant, check if it's a public room
      if @room.private?
        # Private room - cannot send message without being a participant
        respond_to do |format|
          format.html { redirect_to @room, alert: 'You need to request access to send messages in this private room' }
          format.json { render json: { error: 'You need to request access to send messages in this private room' }, status: :forbidden }
        end
        return
      else
        # Public room - automatically add user as participant when they send first message
        @room.room_participants.create(user: current_user)
      end
    end
    
    # Now create the message
    @message = @room.messages.build(message_params)
    @message.user = current_user

    if @message.save
      # Mark room as read for the sender
      ActionCable.server.broadcast(
  "room_#{@room.id}",
  {
    id: @message.id,
    content: @message.content,
    user_id: @message.user_id,
    user_name: @message.user.name,
    time: @message.created_at.strftime('%H:%M')
  }
)

      @room.mark_as_read(current_user)
      
      respond_to do |format|
        format.html { redirect_to @room }
        format.json { render json: {
          id: @message.id,
          content: @message.content,
          user_id: @message.user_id,
          user_name: @message.user.name,
          time: @message.created_at.strftime('%H:%M')
        } }
      end
    else
      respond_to do |format|
        format.html do
          if @room.can_access?(current_user)
            @messages = @room.messages.includes(:user).order(created_at: :asc)
          else
            @messages = []
          end
          @message = Message.new
          @rooms = Room.all.order(created_at: :desc)
          render 'users/dashboard'
        end
        format.json { render json: { errors: @message.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end
  
 def index
  @room = Room.find(params[:room_id])
  
  # Check if user can access this room
  unless @room.can_access?(current_user)
    render json: { error: 'Access denied' }, status: :forbidden
    return
  end
  
  # Use messages_for_user to ensure proper filtering
  @messages = @room.messages_for_user(current_user).includes(:user).order(created_at: :asc)
  
  render json: @messages.map { |message| 
    {
      id: message.id,
      content: message.content,
      user_id: message.user_id,
      user_name: message.user.name,
      time: message.created_at.strftime('%H:%M')
    }
  }
end

  private

  def message_params
    params.require(:message).permit(:content)
  end
  
  def set_room
    @room = Room.find(params[:room_id])
  end
end