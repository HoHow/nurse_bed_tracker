# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_07_27_090000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "beds", force: :cascade do |t|
    t.string "bed_number", null: false
    t.bigint "room_id", null: false
    t.string "status", default: "available", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.date "admission_date"
    t.date "discharge_date"
    t.text "diagnosis"
    t.string "doctor_name"
    t.string "nurse_name"
    t.text "notes"
    t.bigint "patient_id"
    t.index ["bed_number"], name: "index_beds_on_bed_number"
    t.index ["patient_id"], name: "index_beds_on_patient_id"
    t.index ["room_id"], name: "index_beds_on_room_id"
    t.index ["status"], name: "index_beds_on_status"
  end

  create_table "floors", force: :cascade do |t|
    t.string "name"
    t.string "usage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "nursing_appointments", force: :cascade do |t|
    t.bigint "bed_id", null: false
    t.bigint "patient_id", null: false
    t.datetime "scheduled_time", precision: nil, null: false
    t.string "nurse_name", null: false
    t.text "todo_items"
    t.string "appointment_type", default: "routine"
    t.string "priority", default: "normal"
    t.text "notes"
    t.boolean "is_completed", default: false
    t.datetime "completed_at", precision: nil
    t.string "completed_by"
    t.text "completion_notes"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["appointment_type"], name: "index_nursing_appointments_on_appointment_type"
    t.index ["bed_id"], name: "index_nursing_appointments_on_bed_id"
    t.index ["is_completed"], name: "index_nursing_appointments_on_is_completed"
    t.index ["nurse_name"], name: "index_nursing_appointments_on_nurse_name"
    t.index ["patient_id"], name: "index_nursing_appointments_on_patient_id"
    t.index ["priority"], name: "index_nursing_appointments_on_priority"
    t.index ["scheduled_time"], name: "index_nursing_appointments_on_scheduled_time"
  end

  create_table "nursing_records", force: :cascade do |t|
    t.bigint "bed_id", null: false
    t.bigint "patient_id", null: false
    t.datetime "check_time", null: false
    t.string "nurse_name", null: false
    t.text "notes"
    t.string "record_type", default: "routine"
    t.string "vital_signs"
    t.string "medication_given"
    t.string "injection_given"
    t.string "treatment_given"
    t.boolean "patient_condition_good", default: true
    t.text "special_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["bed_id"], name: "index_nursing_records_on_bed_id"
    t.index ["check_time"], name: "index_nursing_records_on_check_time"
    t.index ["nurse_name"], name: "index_nursing_records_on_nurse_name"
    t.index ["patient_id"], name: "index_nursing_records_on_patient_id"
    t.index ["record_type"], name: "index_nursing_records_on_record_type"
  end

  create_table "patients", force: :cascade do |t|
    t.string "name", null: false
    t.string "patient_id", null: false
    t.string "gender"
    t.integer "age"
    t.string "phone"
    t.string "emergency_contact"
    t.string "emergency_phone"
    t.text "medical_history"
    t.text "allergies"
    t.text "notes"
    t.string "blood_type"
    t.string "insurance_provider"
    t.string "insurance_number"
    t.string "primary_doctor"
    t.string "primary_nurse"
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "department"
    t.index ["department"], name: "index_patients_on_department"
    t.index ["is_active"], name: "index_patients_on_is_active"
    t.index ["name"], name: "index_patients_on_name"
    t.index ["patient_id"], name: "index_patients_on_patient_id", unique: true
  end

  create_table "rooms", force: :cascade do |t|
    t.string "room_number"
    t.bigint "floor_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["floor_id"], name: "index_rooms_on_floor_id"
  end

  add_foreign_key "beds", "patients", name: "fk_rails_bed_patient_id"
  add_foreign_key "beds", "rooms", name: "fk_rails_bed_room_id"
  add_foreign_key "nursing_appointments", "beds", name: "fk_rails_nursing_appointment_bed_id"
  add_foreign_key "nursing_appointments", "patients", name: "fk_rails_nursing_appointment_patient_id"
  add_foreign_key "nursing_records", "beds"
  add_foreign_key "nursing_records", "beds", name: "fk_rails_nursing_record_bed_id"
  add_foreign_key "nursing_records", "patients"
  add_foreign_key "nursing_records", "patients", name: "fk_rails_nursing_record_patient_id"
  add_foreign_key "rooms", "floors"
end
