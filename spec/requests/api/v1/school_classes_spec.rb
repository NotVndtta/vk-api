require "swagger_helper"

RSpec.describe "Api::V1::SchoolClasses", type: :request do
  before do
    host! "localhost"
  end

  path "/api/v1/schools/{school_id}/classes" do
    get "Returns a list of classes for the given school" do
      tags "classes"
      produces "application/json"

      parameter name: :school_id, in: :path, type: :integer, description: "School ID"

      response "200", "Successful operation" do
        let(:school) { create(:school) }
        let(:school_id) { school.id }

        context "when school has classes" do
          let!(:class_a) { create(:school_class, school:, number: 1, letter: "A") }
          let!(:class_b) { create(:school_class, school:, number: 7, letter: "B") }

          before do
            create(:student, school:, school_class: class_a)
            create(:student, school:, school_class: class_a)
            create(:student, school:, school_class: class_b)
          end

          run_test! do |response|
            json = JSON.parse(response.body)

            expect(json).to have_key("data")
            expect(json["data"].size).to eq(2)

            ids = json["data"].map { |item| item["id"] }
            expect(ids).to contain_exactly(class_a.id, class_b.id)

            class_a_json = json["data"].find { |item| item["id"] == class_a.id }
            class_b_json = json["data"].find { |item| item["id"] == class_b.id }

            expect(class_a_json).to eq(
              "id" => class_a.id,
              "number" => 1,
              "letter" => "A",
              "students_count" => 2
            )

            expect(class_b_json).to eq(
              "id" => class_b.id,
              "number" => 7,
              "letter" => "B",
              "students_count" => 1
            )
          end
        end

        context "when school has no classes" do
          let(:empty_school) { create(:school) }
          let(:school_id) { empty_school.id }

          run_test! do |response|
            expect(JSON.parse(response.body)).to eq("data" => [])
          end
        end
      end
    end
  end
end
