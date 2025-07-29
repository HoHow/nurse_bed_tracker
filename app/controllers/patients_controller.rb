class PatientsController < ApplicationController
  before_action :set_patient, only: %i[ show edit update destroy ]

  # GET /patients or /patients.json
  def index
    @patients = Patient.active.order(:name)
    
    # 搜尋功能
    if params[:search].present?
      search_term = params[:search]
      @patients = @patients.by_name(search_term).or(@patients.by_patient_id(search_term))
    end
    
    # 科別篩選
    if params[:department].present?
      @patients = @patients.by_department(params[:department])
    end
    
    # 醫生篩選
    if params[:doctor].present?
      @patients = @patients.by_doctor(params[:doctor])
    end
  end

  # GET /patients/1 or /patients/1.json
  def show
  end

  # GET /patients/new
  def new
    @patient = Patient.new
  end

  # GET /patients/1/edit
  def edit
  end

  # POST /patients or /patients.json
  def create
    @patient = Patient.new(patient_params)

    respond_to do |format|
      if @patient.save
        format.html { redirect_to @patient, notice: "病人資料已成功建立。" }
        format.json { render :show, status: :created, location: @patient }
      else
        format.html { 
          flash.now[:alert] = "建立病人資料失敗，請檢查以下錯誤："
          render :new, status: :unprocessable_entity 
        }
        format.json { render json: @patient.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /patients/1 or /patients/1.json
  def update
    respond_to do |format|
      if @patient.update(patient_params)
        format.html { redirect_to @patient, notice: "病人資料已成功更新。" }
        format.json { render :show, status: :ok, location: @patient }
      else
        format.html { 
          flash.now[:alert] = "更新病人資料失敗，請檢查以下錯誤："
          render :edit, status: :unprocessable_entity 
        }
        format.json { render json: @patient.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /patients/1 or /patients/1.json
  def destroy
    if @patient.has_bed?
      respond_to do |format|
        format.html { redirect_to @patient, alert: "無法刪除病人：該病人目前有住院記錄，請先處理住院資料。" }
        format.json { render json: { error: "Cannot delete patient with bed" }, status: :unprocessable_entity }
      end
    else
      @patient.update(is_active: false)
      respond_to do |format|
        format.html { redirect_to patients_path, status: :see_other, notice: "病人資料已成功刪除。" }
        format.json { head :no_content }
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_patient
      @patient = Patient.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def patient_params
      params.require(:patient).permit(
        :name, :patient_id, :gender, :age, :phone,
        :emergency_contact, :emergency_phone, :medical_history,
        :allergies, :notes, :blood_type, :insurance_provider,
        :insurance_number, :primary_doctor, :primary_nurse, 
        :department, :is_active
      )
    end
end 