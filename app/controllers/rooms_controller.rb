class RoomsController < ApplicationController
  before_action :require_user
  
  def index
    # Show ALL chatrooms
    @rooms = Room.all.order(created_at: :desc)
    @room = Room.new
  end

  def show
  @room = Room.find(params[:id])
  
  # Check if user can access this room
  if @room.can_access?(current_user)
    # User is a participant, show messages
    @messages = @room.messages_for_user(current_user).includes(:user).order(created_at: :asc)
  else
    # User is not a participant yet
    @messages = []
  end
  
  @message = Message.new
  @rooms = Room.all.order(created_at: :desc)
  
  render 'users/dashboard'
end

  def create
    @room = Room.new(room_params)
    @room.private = params[:room][:private] == '1'
    
    if @room.save
      # Add the creator as a participant
      @room.room_participants.create(user: current_user)
      
      redirect_to room_path(@room), notice: 'Room was successfully created.'
    else
      @rooms = Room.all.order(created_at: :desc)
      @room_selected = nil
      render 'users/dashboard', status: :unprocessable_entity
    end
  end
  
  def can_access
    @room = Room.find(params[:id])
    
    # Check if user can access the room
    can_access = @room.can_access?(current_user)
    
    # Check if user has pending request (only for private rooms)
    has_pending_request = @room.private? && @room.room_requests.pending.exists?(user: current_user)
    
    render json: {
      can_access: can_access,
      has_pending_request: has_pending_request,
      is_private: @room.private?
    }
  end

  def participants
    @room = Room.find(params[:id])
    
    # Only show participants if user can access the room
    unless @room.can_access?(current_user)
      render json: { error: 'Access denied' }, status: :forbidden
      return
    end
    
    # Get all users who are participants in this room
    participants = @room.users.distinct
    
    render json: participants.map { |user| 
      {
        id: user.id,
        name: user.name,
        email: user.email,
        initial: user.name[0].upcase,
        is_online: true
      }
    }
  end

 def new_messages
  @room = Room.find(params[:id])
  last_message_id = params[:last_id].to_i
  
  # Check access first - only show messages if user is a participant
  unless @room.can_access?(current_user)
    render json: { error: 'Access denied' }, status: :forbidden
    return
  end
  
  # Use messages_for_user method which only returns messages if user is a participant
  @messages = @room.messages_for_user(current_user)
                   .where('id > ?', last_message_id)
                   .includes(:user)
                   .order(created_at: :asc)
  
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
  def join
    @room = Room.find(params[:id])
    
    # Check if room is public and user is not already a participant
    if @room.private?
      render json: { error: 'Cannot join private room directly' }, status: :unprocessable_entity
      return
    end
    
    if @room.room_participants.exists?(user: current_user)
      render json: { error: 'Already a participant' }, status: :unprocessable_entity
      return
    end
    
    # Add user as participant
    @participant = @room.room_participants.create(user: current_user)
    
    if @participant.persisted?
      render json: { success: true, message: 'Successfully joined the room' }
    else
      render json: { error: 'Failed to join room' }, status: :unprocessable_entity
    end
  end
  
  def check_access
    @room = Room.find(params[:id])
    render json: { can_access: @room.can_access?(current_user) }
  end

  private

  def room_params
    params.require(:room).permit(:name, :description, :private)
  end
end