class CreateNursingRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :nursing_records do |t|
      t.belongs_to :bed, null: false, foreign_key: true
      t.belongs_to :patient, null: false, foreign_key: true
      t.datetime :check_time, null: false
      t.string :nurse_name, null: false
      t.text :notes
      t.string :record_type, default: 'routine' # routine, medication, injection, treatment
      t.string :vital_signs # 生命徵象
      t.string :medication_given # 給藥記錄
      t.string :injection_given # 注射記錄
      t.string :treatment_given # 治療記錄
      t.boolean :patient_condition_good, default: true
      t.text :special_notes # 特殊備註

      t.timestamps
    end
    
    add_index :nursing_records, :check_time
    add_index :nursing_records, :record_type
    add_index :nursing_records, :nurse_name
  end
end 