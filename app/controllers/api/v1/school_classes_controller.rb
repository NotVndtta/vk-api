# typed: strict

module Api
  module V1
    class SchoolClassesController < BaseController
      extend T::Sig

      sig { void }
      def index
        school_classes = SchoolClass.where(school_id: params[:school_id])

        render json: {data: SchoolClassSerializer.new(school_classes).serializable_hash}, status: :ok
      end
    end
  end
end
