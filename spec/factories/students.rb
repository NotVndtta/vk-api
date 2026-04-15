# typed: false

FactoryBot.define do
  factory :student do
    school_class

    school { school_class.school }

    first_name { Faker::Name.first_name }
    last_name { Faker::Name.middle_name }
    surname { Faker::Name.last_name }
  end
end
