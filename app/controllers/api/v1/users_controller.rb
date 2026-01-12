# app/controllers/api/v1/users_controller.rb
module Api
  module V1
    class UsersController < BaseController
      def create
        user = User.new(user_params)

        if user.save
          render json: { message: "User created", user: user }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

     # POST /api/v1/users/sign_in
    def sign_in
      user = User.find_by(email: params[:email])
      if user && user.password == params[:password]
        session[:user_id] = user.id
        render json: { 
          status: 'success', 
          message: 'User logged in successfully', 
          user: user 
        }, status: :ok
      else
        render json: { 
          status: 'error', 
          message: 'Invalid email or password'
        }, status: :unprocessable_entity
      end
    end
    def sign_up
      user = User.new(user_params)

      if user.save
        render json: {
          status: 'success',
          message: 'User signed up successfully',
          user: user
        }, status: :created
      else
        render json: {
          status: 'error',
          message: 'Signup failed',
          errors: user.errors.full_messages
        }, status: :unprocessable_entity
      end
    end

    private

    def user_params
      params.require(:user).permit(:name, :email, :password)
    end
    end
  end
end
