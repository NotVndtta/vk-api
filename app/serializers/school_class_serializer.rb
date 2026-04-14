# typed: true

class SchoolClassSerializer
  include Alba::Resource

  attributes :id, :number, :letter, :students_count
end
