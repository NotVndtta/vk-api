Student.destroy_all
SchoolClass.destroy_all
School.destroy_all

puts "Creating school..."
school = School.create!(
  name: "Школа №1"
)

puts "Creating classes..."
class_1a = SchoolClass.create!(
  school: school,
  number: 1,
  letter: "А"
)

class_1b = SchoolClass.create!(
  school: school,
  number: 1,
  letter: "Б"
)

puts "Creating students..."
Student.create!(
  first_name: "Иван",
  last_name: "Иванов",
  surname: "Иванович",
  school: school,
  school_class: class_1a
)

Student.create!(
  first_name: "Петр",
  last_name: "Петров",
  surname: "Петрович",
  school: school,
  school_class: class_1a
)

Student.create!(
  first_name: "Сидор",
  last_name: "Сидоров",
  surname: "Сидорович",
  school: school,
  school_class: class_1a
)

Student.create!(
  first_name: "Анна",
  last_name: "Смирнова",
  surname: "Олеговна",
  school: school,
  school_class: class_1b
)

puts "School ID: #{school.id}"
puts "Class 1A ID: #{class_1a.id}, students_count: #{class_1a.reload.students_count}"
puts "Class 1B ID: #{class_1b.id}, students_count: #{class_1b.reload.students_count}"
puts "Students count total: #{Student.count}"
