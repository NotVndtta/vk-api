# typed: strict

class Student < ApplicationRecord
  extend T::Sig

  belongs_to :school
  belongs_to :school_class, counter_cache: true

  after_create :generate_auth_token!

  validates :first_name, :last_name, :surname, presence: true
  validates :auth_token, uniqueness: true, allow_nil: true

  validate :school_class_belongs_to_school

  private

  sig { void }
  def school_class_belongs_to_school
    current_school = school
    current_school_class = school_class

    return if current_school.nil? || current_school_class.nil?
    return if current_school_class.school_id == current_school.id

    errors.add(:school_class, "must belong to the specified school")
  end

  sig { void }
  def generate_auth_token!
    salt = ENV.fetch("AUTH_TOKEN_SALT", "fallback_salt")
    token = Digest::SHA256.hexdigest("#{id}#{salt}")

    update_column(:auth_token, token)
  end
end
