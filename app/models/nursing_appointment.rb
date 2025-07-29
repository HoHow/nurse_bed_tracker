class NursingAppointment < ApplicationRecord
  belongs_to :bed
  belongs_to :patient
  
  validates :scheduled_time, presence: { message: "預約時間不能為空" }
  validates :nurse_name, presence: { message: "護理師姓名不能為空" }
  validates :appointment_type, inclusion: { in: %w[routine medication injection treatment special], message: "預約類型無效" }
  validates :priority, inclusion: { in: %w[low normal high urgent], message: "優先級無效" }
  
  # 預約類型的中文說明
  def appointment_type_text
    case appointment_type
    when 'routine'
      '例行查房'
    when 'medication'
      '給藥預約'
    when 'injection'
      '注射預約'
    when 'treatment'
      '治療預約'
    when 'special'
      '特殊預約'
    else
      '未知'
    end
  end
  
  # 預約類型的顏色
  def appointment_type_color
    case appointment_type
    when 'routine'
      'primary'
    when 'medication'
      'success'
    when 'injection'
      'warning'
    when 'treatment'
      'info'
    when 'special'
      'danger'
    else
      'secondary'
    end
  end
  
  # 優先級的中文說明
  def priority_text
    case priority
    when 'low'
      '低'
    when 'normal'
      '一般'
    when 'high'
      '高'
    when 'urgent'
      '緊急'
    else
      '未知'
    end
  end
  
  # 優先級的顏色
  def priority_color
    case priority
    when 'low'
      'secondary'
    when 'normal'
      'primary'
    when 'high'
      'warning'
    when 'urgent'
      'danger'
    else
      'light'
    end
  end
  
  # 狀態的中文說明
  def status_text
    is_completed? ? '已完成' : '待執行'
  end
  
  # 狀態的顏色
  def status_color
    is_completed? ? 'success' : 'warning'
  end
  
  # 獲取預約時間的格式化顯示
  def scheduled_time_display
    scheduled_time.strftime('%Y-%m-%d %H:%M')
  end
  
  # 獲取完成時間的格式化顯示
  def completed_time_display
    completed_at&.strftime('%Y-%m-%d %H:%M')
  end
  
  # 檢查是否已過期
  def overdue?
    !is_completed? && scheduled_time < Time.current
  end
  
  # 檢查是否即將到來（1小時內）
  def upcoming?
    !is_completed? && scheduled_time > Time.current && scheduled_time <= 1.hour.from_now
  end
  
  # 獲取簡短摘要
  def summary
    summary_parts = []
    summary_parts << appointment_type_text
    summary_parts << "護理師: #{nurse_name}"
    summary_parts << scheduled_time_display
    summary_parts << "優先級: #{priority_text}"
    summary_parts.join(' | ')
  end
  
  # 完成預約
  def complete!(completed_by, completion_notes = nil)
    update!(
      is_completed: true,
      completed_at: Time.current,
      completed_by: completed_by,
      completion_notes: completion_notes
    )
  end
  
  # 搜尋範圍
  scope :by_patient, ->(patient_id) { where(patient_id: patient_id) if patient_id.present? }
  scope :by_bed, ->(bed_id) { where(bed_id: bed_id) if bed_id.present? }
  scope :by_nurse, ->(nurse_name) { where("nurse_name ILIKE ?", "%#{nurse_name}%") if nurse_name.present? }
  scope :by_appointment_type, ->(appointment_type) { where(appointment_type: appointment_type) if appointment_type.present? }
  scope :by_priority, ->(priority) { where(priority: priority) if priority.present? }
  scope :by_status, ->(is_completed) { where(is_completed: is_completed) if is_completed.present? }
  scope :by_date_range, ->(start_date, end_date) { 
    where(scheduled_time: start_date.beginning_of_day..end_date.end_of_day) if start_date.present? && end_date.present?
  }
  scope :upcoming, -> { where(is_completed: false).where('scheduled_time > ?', Time.current).order(:scheduled_time) }
  scope :overdue, -> { where(is_completed: false).where('scheduled_time < ?', Time.current).order(:scheduled_time) }
  scope :completed, -> { where(is_completed: true).order(completed_at: :desc) }
  scope :pending, -> { where(is_completed: false).order(:scheduled_time) }
  
  # 預約類型選項
  def self.appointment_type_options
    [
      ['例行查房', 'routine'],
      ['給藥預約', 'medication'],
      ['注射預約', 'injection'],
      ['治療預約', 'treatment'],
      ['特殊預約', 'special']
    ]
  end
  
  # 優先級選項
  def self.priority_options
    [
      ['低', 'low'],
      ['一般', 'normal'],
      ['高', 'high'],
      ['緊急', 'urgent']
    ]
  end
end 