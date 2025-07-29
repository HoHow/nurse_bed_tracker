class CreatePatients < ActiveRecord::Migration[8.0]
  def change
    create_table :patients do |t|
      t.string :name, null: false
      t.string :patient_id, null: false
      t.string :gender
      t.integer :age
      t.string :phone
      t.string :emergency_contact
      t.string :emergency_phone
      t.text :medical_history
      t.text :allergies
      t.text :notes
      t.string :blood_type
      t.string :insurance_provider
      t.string :insurance_number
      t.string :primary_doctor
      t.string :primary_nurse
      t.string :department
      t.boolean :is_active, default: true

      t.timestamps
    end
    
    add_index :patients, :patient_id, unique: true
    add_index :patients, :name
    add_index :patients, :is_active
    add_index :patients, :department
  end
end 