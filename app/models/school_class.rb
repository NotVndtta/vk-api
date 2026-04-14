class SchoolClass < ApplicationRecord
  belongs_to :school

  validates :number, :letter, presence: true

  alidates :letter, uniqueness: { 
    scope: [:school_id, :number], 
    case_sensitive: false
  }
end
