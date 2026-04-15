# typed: strict

module Api
  module V1
    class StudentsController < BaseController
      before_action :authenticate_user!, only: [:destroy]

      rescue_from ActiveRecord::RecordInvalid, with: :handle_invalid_record
      rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found

      sig { void }
      def index
        students = Student.where(school_id: params[:school_id], school_class_id: params[:class_id])

        render json: {data: StudentSerializer.new(students).serializable_hash}, status: :ok
      end

      sig { void }
      def create
        student = Student.new(student_params)

        student.save!

        response.headers["X-Auth-Token"] = T.must(student.auth_token)

        render json: StudentSerializer.new(student).serializable_hash, status: :created
      end

      sig { void }
      def destroy
        student = Student.find(params[:user_id])
        return render json: {description: "Invalid authorization"}, status: :unauthorized if student != current_student

        student.destroy!
        head :no_content
      end

      private

      sig { returns(ActionController::Parameters) }
      def student_params
        permitted = params.permit(:first_name, :last_name, :surname, :class_id, :school_id)

        permitted[:school_class_id] = permitted.delete(:class_id) if permitted[:class_id]
        permitted
      end

      sig { params(exception: ActiveRecord::RecordInvalid).void }
      def handle_invalid_record(exception)
        render json: {
          description: "Invalid input",
          errors: exception.record.errors.full_messages
        }, status: :method_not_allowed
      end

      sig { params(_exception: ActiveRecord::RecordNotFound).void }
      def handle_not_found(_exception)
        render json: {description: "Invalid student ID"}, status: :bad_request
      end
    end
  end
end
