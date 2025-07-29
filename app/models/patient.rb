class Patient < ApplicationRecord
  has_many :beds, dependent: :nullify
  has_many :nursing_records, dependent: :destroy
  has_many :nursing_appointments, dependent: :destroy
  
  validates :name, presence: { message: "病人姓名不能為空" }
  validates :patient_id, presence: { message: "病人ID不能為空" }, uniqueness: { message: "病人ID已存在" }
  validates :gender, inclusion: { in: %w[male female other], allow_blank: true }
  validates :age, numericality: { greater_than: 0, less_than: 150 }, allow_blank: true
  validates :blood_type, inclusion: { in: %w[A+ A- B+ B- AB+ AB- O+ O-], allow_blank: true }
  validates :department, inclusion: { in: %w[內科 外科 婦產科 小兒科 急診科 加護病房 手術室 門診部], allow_blank: true }
  
  # 當病人被分配到新病床時，自動清除之前的病床關聯
  after_save :clear_previous_bed_assignment, if: :saved_change_to_id?
  
  # 病人性別的中文說明
  def gender_text
    case gender
    when 'male'
      '男'
    when 'female'
      '女'
    when 'other'
      '其他'
    else
      '未指定'
    end
  end
  
  # 血型的中文說明
  def blood_type_text
    blood_type.present? ? blood_type : '未指定'
  end
  
  # 科別的中文說明
  def department_text
    department.present? ? department : '未指定'
  end
  
  # 獲取病人基本資料摘要
  def summary
    info = []
    info << name
    info << "#{age}歲" if age.present?
    info << gender_text if gender.present?
    info.join(' ')
  end
  
  # 檢查是否有病床
  def has_bed?
    beds.exists?
  end
  
  # 獲取當前病床
  def current_bed
    beds.where(status: ['occupied', 'reserved']).first
  end
  
  # 獲取住院狀態
  def admission_status
    if current_bed.present?
      "住院中 (#{current_bed.room.room_number} - #{current_bed.bed_number})"
    else
      "未住院"
    end
  end
  
  # 獲取保險狀態
  def insurance_status
    if insurance_provider.present? && insurance_number.present?
      "#{insurance_provider} (#{insurance_number})"
    else
      "無保險資料"
    end
  end
  
  # 獲取最近的護理記錄
  def latest_nursing_record
    nursing_records.recent.first
  end
  
  # 獲取今日護理記錄數量
  def today_nursing_records_count
    nursing_records.where(check_time: Date.current.beginning_of_day..Date.current.end_of_day).count
  end
  
  # 獲取最近的護理預約
  def latest_nursing_appointment
    nursing_appointments.pending.first
  end
  
  # 獲取今日護理預約數量
  def today_nursing_appointments_count
    nursing_appointments.where(scheduled_time: Date.current.beginning_of_day..Date.current.end_of_day).count
  end
  
  # 獲取待執行的護理預約數量
  def pending_nursing_appointments_count
    nursing_appointments.pending.count
  end
  
  # 獲取過期的護理預約數量
  def overdue_nursing_appointments_count
    nursing_appointments.overdue.count
  end
  
  # 搜尋範圍
  scope :active, -> { where(is_active: true) }
  scope :inactive, -> { where(is_active: false) }
  scope :by_name, ->(name) { where("name ILIKE ?", "%#{name}%") if name.present? }
  scope :by_patient_id, ->(patient_id) { where("patient_id ILIKE ?", "%#{patient_id}%") if patient_id.present? }
  scope :by_department, ->(department) { where(department: department) if department.present? }
  scope :by_doctor, ->(doctor) { where("primary_doctor ILIKE ?", "%#{doctor}%") if doctor.present? }
  
  # 科別選項
  def self.department_options
    [
      ['內科', '內科'],
      ['外科', '外科'],
      ['婦產科', '婦產科'],
      ['小兒科', '小兒科'],
      ['急診科', '急診科'],
      ['加護病房', '加護病房'],
      ['手術室', '手術室'],
      ['門診部', '門診部']
    ]
  end
  
  private
  
  def clear_previous_bed_assignment
    # 當病人被分配到新病床時，清除其他病床的關聯
    Bed.where(patient_id: id).where.not(id: beds.pluck(:id)).update_all(patient_id: nil, status: 'available')
  end
end 