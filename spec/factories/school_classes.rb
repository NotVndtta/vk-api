# typed: false

FactoryBot.define do
  factory :school_class do
    school
    number { rand(1..11) }
    letter { %w[А Б В Г].sample }
  end
end
