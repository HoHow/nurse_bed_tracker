class Floor < ApplicationRecord
  has_many :rooms, dependent: :destroy
  has_many :beds, through: :rooms
  
  validates :name, presence: true
  validates :usage, presence: true
  
  # 檢查樓層是否有病床
  def has_beds?
    beds.exists?
  end
  
  # 獲取樓層的病床總數
  def total_bed_count
    beds.count
  end
  
  # 獲取樓層的可用病床數量
  def available_bed_count
    beds.where(status: 'available').count
  end
  
  # 獲取樓層用途的中文顯示
  def usage_text
    case usage
    when 'general'
      '一般病房'
    when 'icu'
      '加護病房'
    when 'operating_room'
      '手術室'
    when 'outpatient'
      '門診'
    when 'emergency'
      '急診'
    when 'administration'
      '行政辦公室'
    when 'other'
      '其他'
    else
      usage
    end
  end
end
