# typed: strict

class Api::V1::BaseController < ApplicationController
  extend T::Sig

  include ActionController::HttpAuthentication::Token::ControllerMethods

  private

  sig { void }
  def authenticate_user!
    @current_student = T.let(nil, T.nilable(Student))

    authenticate_with_http_token do |token, _options|
      @current_student = Student.find_by(auth_token: token)
    end

    unless @current_student
      render json: {description: "Invalid authorization"}, status: :unauthorized
    end
  end

  sig { returns(Student) }
  def current_student
    T.must(@current_student)
  end
end
