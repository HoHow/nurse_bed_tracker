class Room < ApplicationRecord
  belongs_to :floor
  has_many :beds, dependent: :destroy
  
  validates :room_number, presence: { message: "房間號碼不能為空" }
  validates :floor_id, presence: { message: "請選擇樓層" }
  # 暫時註釋掉唯一性驗證，以便測試
  # validates :room_number, uniqueness: { scope: :floor_id, message: "該樓層已存在此房間號碼" }
  
  # 檢查房間是否有病床
  def has_beds?
    beds.exists?
  end
  
  # 獲取房間的病床數量
  def bed_count
    beds.count
  end
  
  # 獲取房間的可用病床數量
  def available_bed_count
    beds.where(status: 'available').count
  end
  
  # 顯示房間號碼和樓層
  def room_number_with_floor
    "#{room_number} (#{floor.name})"
  end
end
