class CreateStudents < ActiveRecord::Migration[8.0]
  def change
    create_table :students do |t|
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :surname, null: false
      t.references :school, null: false, foreign_key: true
      t.references :school_class, null: false, foreign_key: true
      t.string :auth_token

      t.timestamps
    end
  end
end
