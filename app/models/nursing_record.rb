class NursingRecord < ApplicationRecord
  belongs_to :bed
  belongs_to :patient
  
  validates :check_time, presence: { message: "查床時間不能為空" }
  validates :nurse_name, presence: { message: "護理師姓名不能為空" }
  validates :record_type, inclusion: { in: %w[routine medication injection treatment], message: "記錄類型無效" }
  
  # 記錄類型的中文說明
  def record_type_text
    case record_type
    when 'routine'
      '例行查床'
    when 'medication'
      '給藥記錄'
    when 'injection'
      '注射記錄'
    when 'treatment'
      '治療記錄'
    else
      '未知'
    end
  end
  
  # 記錄類型的顏色
  def record_type_color
    case record_type
    when 'routine'
      'primary'
    when 'medication'
      'success'
    when 'injection'
      'warning'
    when 'treatment'
      'info'
    else
      'secondary'
    end
  end
  
  # 病人狀況的中文說明
  def patient_condition_text
    patient_condition_good? ? '良好' : '需注意'
  end
  
  # 病人狀況的顏色
  def patient_condition_color
    patient_condition_good? ? 'success' : 'danger'
  end
  
  # 獲取查床時間的格式化顯示
  def check_time_display
    check_time.strftime('%Y-%m-%d %H:%M')
  end
  
  # 獲取簡短摘要
  def summary
    summary_parts = []
    summary_parts << record_type_text
    summary_parts << "護理師: #{nurse_name}"
    summary_parts << check_time_display
    
    if medication_given.present?
      summary_parts << "給藥: #{medication_given}"
    end
    
    if injection_given.present?
      summary_parts << "注射: #{injection_given}"
    end
    
    if treatment_given.present?
      summary_parts << "治療: #{treatment_given}"
    end
    
    summary_parts.join(' | ')
  end
  
  # 搜尋範圍
  scope :by_patient, ->(patient_id) { where(patient_id: patient_id) if patient_id.present? }
  scope :by_bed, ->(bed_id) { where(bed_id: bed_id) if bed_id.present? }
  scope :by_nurse, ->(nurse_name) { where("nurse_name ILIKE ?", "%#{nurse_name}%") if nurse_name.present? }
  scope :by_record_type, ->(record_type) { where(record_type: record_type) if record_type.present? }
  scope :by_date_range, ->(start_date, end_date) { 
    where(check_time: start_date.beginning_of_day..end_date.end_of_day) if start_date.present? && end_date.present?
  }
  scope :recent, -> { order(check_time: :desc) }
  
  # 記錄類型選項
  def self.record_type_options
    [
      ['例行查床', 'routine'],
      ['給藥記錄', 'medication'],
      ['注射記錄', 'injection'],
      ['治療記錄', 'treatment']
    ]
  end
end 