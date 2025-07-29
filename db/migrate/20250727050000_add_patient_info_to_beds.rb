class AddPatientInfoToBeds < ActiveRecord::Migration[8.0]
  def change
    add_column :beds, :patient_name, :string
    add_column :beds, :patient_id, :string
    add_column :beds, :patient_gender, :string
    add_column :beds, :patient_age, :integer
    add_column :beds, :patient_phone, :string
    add_column :beds, :patient_emergency_contact, :string
    add_column :beds, :patient_emergency_phone, :string
    add_column :beds, :admission_date, :date
    add_column :beds, :discharge_date, :date
    add_column :beds, :diagnosis, :text
    add_column :beds, :doctor_name, :string
    add_column :beds, :nurse_name, :string
    add_column :beds, :notes, :text
  end
end 