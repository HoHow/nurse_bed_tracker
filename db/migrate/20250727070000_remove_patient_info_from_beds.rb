class RemovePatientInfoFromBeds < ActiveRecord::Migration[8.0]
  def change
    # 移除病人資料欄位
    remove_column :beds, :patient_name, :string
    remove_column :beds, :patient_id, :string
    remove_column :beds, :patient_gender, :string
    remove_column :beds, :patient_age, :integer
    remove_column :beds, :patient_phone, :string
    remove_column :beds, :patient_emergency_contact, :string
    remove_column :beds, :patient_emergency_phone, :string
    
    # 添加病人關聯
    add_reference :beds, :patient, null: true, foreign_key: true
  end
end 