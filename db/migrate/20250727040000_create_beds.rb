class CreateBeds < ActiveRecord::Migration[8.0]
  def change
    create_table :beds do |t|
      t.string :bed_number, null: false
      t.references :room, null: false, foreign_key: true
      t.string :status, default: 'available', null: false

      t.timestamps
    end
    
    add_index :beds, :bed_number
    add_index :beds, :status
  end
end 