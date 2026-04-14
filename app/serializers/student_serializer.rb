# typed: true

class StudentSerializer
  include Alba::Resource

  attributes :id, :first_name, :last_name, :surname, :school_id

  attribute :class_id do |student|
    student.school_class_id
  end
end
