class Bed < ApplicationRecord
  belongs_to :room
  belongs_to :patient, optional: true
  has_many :nursing_records, dependent: :destroy
  has_many :nursing_appointments, dependent: :destroy
  
  validates :bed_number, presence: true
  validates :status, presence: true, inclusion: { in: %w[available occupied reserved maintenance] }
  
  # 當病人被分配時，自動將狀態設為已佔用
  before_save :update_status_when_patient_assigned
  
  # 病床狀態的中文說明
  def status_text
    case status
    when 'available'
      '可用'
    when 'occupied'
      '已佔用'
    when 'reserved'
      '已預約'
    when 'maintenance'
      '維護中'
    else
      '未知'
    end
  end
  
  # 病床狀態的顏色
  def status_color
    case status
    when 'available'
      'success'
    when 'occupied'
      'danger'
    when 'reserved'
      'warning'
    when 'maintenance'
      'secondary'
    else
      'light'
    end
  end
  
  # 檢查是否有病人資料
  def has_patient_info?
    patient.present?
  end
  
  # 獲取病人基本資料摘要
  def patient_summary
    if has_patient_info?
      patient.summary
    else
      '無病人資料'
    end
  end
  
  # 獲取住院天數
  def admission_days
    return nil unless admission_date.present?
    end_date = discharge_date.present? ? discharge_date : Date.current
    (end_date - admission_date).to_i
  end
  
  # 檢查是否已出院
  def discharged?
    discharge_date.present?
  end
  
  # 獲取住院狀態
  def admission_status
    if discharged?
      '已出院'
    elsif admission_date.present?
      "住院中 (#{admission_days}天)"
    else
      '未住院'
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
  
  private
  
  def update_status_when_patient_assigned
    # 如果病人ID有變化且不為空，自動將狀態設為已佔用
    if patient_id_changed? && patient_id.present?
      self.status = 'occupied'
    end
  end
end 