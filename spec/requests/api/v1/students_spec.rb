require "swagger_helper"

RSpec.describe "Api::V1::Students", type: :request do
  before do
    host! "localhost"
  end

  path "/api/v1/schools/{school_id}/classes/{class_id}/students" do
    get "Returns a list of students for the given class and school" do
      tags "students"
      produces "application/json"

      parameter name: :school_id, in: :path, type: :integer, description: "School ID"
      parameter name: :class_id, in: :path, type: :integer, description: "Class ID"

      response "200", "Successful operation" do
        schema type: :object,
          properties: {
            data: {
              type: :array,
              items: {
                type: :object,
                required: %w[id first_name last_name surname school_id class_id],
                properties: {
                  id: {type: :integer, format: :int64},
                  first_name: {type: :string},
                  last_name: {type: :string},
                  surname: {type: :string},
                  school_id: {type: :integer, format: :int32},
                  class_id: {type: :integer, format: :int32}
                }
              }
            }
          }

        let(:school) { create(:school) }
        let(:school_class) { create(:school_class, school:) }
        let(:school_id) { school.id }
        let(:class_id) { school_class.id }

        context "when class has students" do
          let!(:student_1) { create(:student, school:, school_class:, first_name: "John") }
          let!(:student_2) { create(:student, school:, school_class:, first_name: "Jane") }

          run_test! do |response|
            json = JSON.parse(response.body)

            expect(json).to have_key("data")
            expect(json["data"].size).to eq(2)

            ids = json["data"].map { |item| item["id"] }
            expect(ids).to contain_exactly(student_1.id, student_2.id)

            expect(json["data"].first.keys).to contain_exactly(
              "id", "first_name", "last_name", "surname", "school_id", "class_id"
            )
          end
        end

        context "when class has no students" do
          run_test! do |response|
            expect(JSON.parse(response.body)).to eq("data" => [])
          end
        end
      end
    end
  end

  path "/api/v1/students" do
    post "Registers a new student" do
      tags "students"
      consumes "application/json"
      produces "application/json"

      parameter name: :student_params, in: :body, schema: {
        type: :object,
        properties: {
          first_name: {type: :string},
          last_name: {type: :string},
          surname: {type: :string},
          class_id: {type: :integer},
          school_id: {type: :integer}
        },
        required: %w[first_name last_name surname class_id school_id]
      }

      response "201", "Successful operation" do
        header "X-Auth-Token", schema: {type: :string}, description: "Token for authorization"

        schema type: :object,
          required: %w[id first_name last_name surname school_id class_id],
          properties: {
            id: {type: :integer, format: :int64},
            first_name: {type: :string},
            last_name: {type: :string},
            surname: {type: :string},
            school_id: {type: :integer, format: :int32},
            class_id: {type: :integer, format: :int32}
          }

        let(:school) { create(:school) }
        let(:school_class) { create(:school_class, school:) }
        let(:student_params) do
          {
            first_name: "Alexey",
            last_name: "Pryadko",
            surname: "Igorevich",
            class_id: school_class.id,
            school_id: school.id
          }
        end

        run_test! do |response|
          expect(response.headers["X-Auth-Token"]).to be_present

          json = JSON.parse(response.body)
          expect(json).to include(
            "id" => be_a(Integer),
            "first_name" => "Alexey",
            "last_name" => "Pryadko",
            "surname" => "Igorevich",
            "school_id" => school.id,
            "class_id" => school_class.id
          )

          expect(json.keys).to contain_exactly(
            "id", "first_name", "last_name", "surname", "school_id", "class_id"
          )

          created_student = Student.find(json["id"])
          expect(response.headers["X-Auth-Token"]).to eq(created_student.auth_token)
        end
      end

      response "405", "Invalid input" do
        schema type: :object,
          required: %w[description errors],
          properties: {
            description: {type: :string},
            errors: {
              type: :array,
              items: {type: :string}
            }
          }

        let(:school) { create(:school) }
        let(:school_class) { create(:school_class, school:) }

        context "with blank parameters" do
          let(:student_params) do
            {
              first_name: "",
              last_name: "",
              surname: "",
              class_id: school_class.id,
              school_id: school.id
            }
          end

          run_test! do |response|
            json = JSON.parse(response.body)

            expect(json["description"]).to eq("Invalid input")
            expect(json["errors"]).to include(
              "First name can't be blank",
              "Last name can't be blank",
              "Surname can't be blank"
            )
          end
        end

        context "when class does not belong to school" do
          let(:other_school) { create(:school) }
          let(:other_class) { create(:school_class, school: other_school) }
          let(:student_params) do
            {
              first_name: "Alexey",
              last_name: "Pryadko",
              surname: "Igorevich",
              class_id: other_class.id,
              school_id: school.id
            }
          end

          run_test! do |response|
            json = JSON.parse(response.body)
            expect(json["description"]).to eq("Invalid input")
          end
        end
      end
    end
  end

  path "/api/v1/students/{user_id}" do
    delete "Deletes a student" do
      tags "students"
      security [bearerAuth: []]

      parameter name: :user_id, in: :path, type: :integer, format: :int64

      response "204", "Successful operation" do
        let!(:student) { create(:student) }
        let(:user_id) { student.id }
        let(:Authorization) { "Bearer #{student.auth_token}" }

        run_test! do
          expect(Student.exists?(student.id)).to be(false)
        end
      end

      response "401", "Invalid authorization" do
        schema type: :object,
          required: %w[description],
          properties: {
            description: {type: :string}
          }

        let!(:student) { create(:student) }
        let(:user_id) { student.id }

        context "with wrong token string" do
          let(:Authorization) { "Bearer wrong_token" }

          run_test! do |response|
            json = JSON.parse(response.body)
            expect(json["description"]).to eq("Invalid authorization")
          end
        end

        context "with another student token" do
          let!(:other_student) { create(:student) }
          let(:Authorization) { "Bearer #{other_student.auth_token}" }

          run_test! do |response|
            json = JSON.parse(response.body)
            expect(json["description"]).to eq("Invalid authorization")
          end
        end
      end

      response "400", "Invalid student ID" do
        schema type: :object,
          required: %w[description],
          properties: {
            description: {type: :string}
          }

        let!(:student) { create(:student) }
        let(:user_id) { 999_999 }
        let(:Authorization) { "Bearer #{student.auth_token}" }

        run_test! do |response|
          json = JSON.parse(response.body)
          expect(json["description"]).to eq("Invalid student ID")
        end
      end
    end
  end
end
