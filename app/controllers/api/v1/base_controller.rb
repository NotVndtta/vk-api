class Api::V1::BaseController < ApplicationController
  include ActionController::HttpAuthentication::Token::ControllerMethods

  private

  def authenticate_user!
    authenticate_with_http_token do |token, _options|
      @current_student = Student.find_by(auth_token: token)
    end

    unless @current_student
      render json: { description: 'Invalid authorization' }, status: :unauthorized
    end
  end
end