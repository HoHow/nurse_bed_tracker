class CreateFloors < ActiveRecord::Migration[8.0]
  def change
    create_table :floors do |t|
      t.string :name
      t.string :usage

      t.timestamps
    end
  end
end
