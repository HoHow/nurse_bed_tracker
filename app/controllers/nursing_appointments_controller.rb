class NursingAppointmentsController < ApplicationController
  before_action :set_nursing_appointment, only: %i[ show edit update destroy complete ]
  before_action :set_bed, only: %i[ new create index ]

  # GET /nursing_appointments or /nursing_appointments.json
  def index
    @nursing_appointments = NursingAppointment.includes(:bed, :patient).order(:scheduled_time)
    
    # 篩選功能
    if params[:patient_id].present?
      @nursing_appointments = @nursing_appointments.by_patient(params[:patient_id])
    end
    
    if params[:bed_id].present?
      @nursing_appointments = @nursing_appointments.by_bed(params[:bed_id])
    end
    
    if params[:nurse_name].present?
      @nursing_appointments = @nursing_appointments.by_nurse(params[:nurse_name])
    end
    
    if params[:appointment_type].present?
      @nursing_appointments = @nursing_appointments.by_appointment_type(params[:appointment_type])
    end
    
    if params[:priority].present?
      @nursing_appointments = @nursing_appointments.by_priority(params[:priority])
    end
    
    if params[:status].present?
      @nursing_appointments = @nursing_appointments.by_status(params[:status] == 'completed')
    end
    
    if params[:start_date].present? && params[:end_date].present?
      @nursing_appointments = @nursing_appointments.by_date_range(
        Date.parse(params[:start_date]), 
        Date.parse(params[:end_date])
      )
    end
    
    # 預設顯示待執行的預約
    if params[:status].blank?
      @nursing_appointments = @nursing_appointments.pending
    end
  end

  # GET /nursing_appointments/1 or /nursing_appointments/1.json
  def show
  end

  # GET /nursing_appointments/new
  def new
    @nursing_appointment = NursingAppointment.new
    @nursing_appointment.bed = @bed if @bed
    @nursing_appointment.patient = @bed.patient if @bed&.patient
    @nursing_appointment.scheduled_time = Time.current + 1.hour
    @nursing_appointment.nurse_name = @bed&.nurse_name || ''
  end

  # GET /nursing_appointments/1/edit
  def edit
  end

  # POST /nursing_appointments or /nursing_appointments.json
  def create
    @nursing_appointment = NursingAppointment.new(nursing_appointment_params)

    respond_to do |format|
      if @nursing_appointment.save
        format.html { redirect_to nursing_appointments_path, notice: "護理預約已成功建立！預約時間：#{@nursing_appointment.scheduled_time_display}" }
        format.json { render :show, status: :created, location: @nursing_appointment }
      else
        format.html { 
          flash.now[:alert] = "建立護理預約失敗，請檢查以下錯誤："
          render :new, status: :unprocessable_entity 
        }
        format.json { render json: @nursing_appointment.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /nursing_appointments/1 or /nursing_appointments/1.json
  def update
    respond_to do |format|
      if @nursing_appointment.update(nursing_appointment_params)
        format.html { redirect_to @nursing_appointment, notice: "護理預約已成功更新。" }
        format.json { render :show, status: :ok, location: @nursing_appointment }
      else
        format.html { 
          flash.now[:alert] = "更新護理預約失敗，請檢查以下錯誤："
          render :edit, status: :unprocessable_entity 
        }
        format.json { render json: @nursing_appointment.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /nursing_appointments/1 or /nursing_appointments/1.json
  def destroy
    @nursing_appointment.destroy!

    respond_to do |format|
      format.html { redirect_to nursing_appointments_url, notice: "護理預約已成功刪除。" }
      format.json { head :no_content }
    end
  end

  # PATCH/PUT /nursing_appointments/1/complete
  def complete
    respond_to do |format|
      if @nursing_appointment.complete!(params[:completed_by], params[:completion_notes])
        format.html { redirect_to @nursing_appointment, notice: "護理預約已標記為完成。" }
        format.json { render :show, status: :ok, location: @nursing_appointment }
      else
        format.html { 
          flash.now[:alert] = "完成護理預約失敗，請檢查以下錯誤："
          render :show, status: :unprocessable_entity 
        }
        format.json { render json: @nursing_appointment.errors, status: :unprocessable_entity }
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_nursing_appointment
      @nursing_appointment = NursingAppointment.find(params[:id])
    end
    
    def set_bed
      @bed = Bed.find(params[:bed_id]) if params[:bed_id].present?
    end

    # Only allow a list of trusted parameters through.
    def nursing_appointment_params
      params.require(:nursing_appointment).permit(
        :bed_id, :patient_id, :scheduled_time, :nurse_name, :todo_items,
        :appointment_type, :priority, :notes
      )
    end
end 