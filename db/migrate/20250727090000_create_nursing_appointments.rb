class CreateNursingAppointments < ActiveRecord::Migration[8.0]
  def change
    create_table :nursing_appointments do |t|
      t.belongs_to :bed, null: false, foreign_key: true
      t.belongs_to :patient, null: false, foreign_key: true
      t.datetime :scheduled_time, null: false
      t.string :nurse_name, null: false
      t.text :todo_items # 待辦事項
      t.string :appointment_type, default: 'routine' # routine, medication, injection, treatment, special
      t.string :priority, default: 'normal' # low, normal, high, urgent
      t.text :notes # 備註
      t.boolean :is_completed, default: false
      t.datetime :completed_at
      t.string :completed_by
      t.text :completion_notes # 完成備註

      t.timestamps
    end
    
    add_index :nursing_appointments, :scheduled_time
    add_index :nursing_appointments, :appointment_type
    add_index :nursing_appointments, :priority
    add_index :nursing_appointments, :is_completed
    add_index :nursing_appointments, :nurse_name
  end
end 