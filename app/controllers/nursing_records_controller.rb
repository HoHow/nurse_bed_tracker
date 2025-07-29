class NursingRecordsController < ApplicationController
  before_action :set_nursing_record, only: %i[ show edit update destroy ]
  before_action :set_bed, only: %i[ new create index ]

  # GET /nursing_records or /nursing_records.json
  def index
    @nursing_records = NursingRecord.includes(:bed, :patient).recent
    
    # 篩選功能
    if params[:patient_id].present?
      @nursing_records = @nursing_records.by_patient(params[:patient_id])
    end
    
    if params[:bed_id].present?
      @nursing_records = @nursing_records.by_bed(params[:bed_id])
    end
    
    if params[:nurse_name].present?
      @nursing_records = @nursing_records.by_nurse(params[:nurse_name])
    end
    
    if params[:record_type].present?
      @nursing_records = @nursing_records.by_record_type(params[:record_type])
    end
    
    if params[:start_date].present? && params[:end_date].present?
      @nursing_records = @nursing_records.by_date_range(
        Date.parse(params[:start_date]), 
        Date.parse(params[:end_date])
      )
    end
  end

  # GET /nursing_records/1 or /nursing_records/1.json
  def show
  end

  # GET /nursing_records/new
  def new
    @nursing_record = NursingRecord.new
    @nursing_record.bed = @bed if @bed
    @nursing_record.patient = @bed.patient if @bed&.patient
    @nursing_record.check_time = Time.current
    @nursing_record.nurse_name = @bed&.nurse_name || ''
  end

  # GET /nursing_records/1/edit
  def edit
  end

  # POST /nursing_records or /nursing_records.json
  def create
    @nursing_record = NursingRecord.new(nursing_record_params)

    respond_to do |format|
      if @nursing_record.save
        format.html { redirect_to nursing_records_path, notice: "護理記錄已成功建立！查床時間：#{@nursing_record.check_time_display}" }
        format.json { render :show, status: :created, location: @nursing_record }
      else
        format.html { 
          flash.now[:alert] = "建立護理記錄失敗，請檢查以下錯誤："
          render :new, status: :unprocessable_entity 
        }
        format.json { render json: @nursing_record.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /nursing_records/1 or /nursing_records/1.json
  def update
    respond_to do |format|
      if @nursing_record.update(nursing_record_params)
        format.html { redirect_to @nursing_record, notice: "護理記錄已成功更新。" }
        format.json { render :show, status: :ok, location: @nursing_record }
      else
        format.html { 
          flash.now[:alert] = "更新護理記錄失敗，請檢查以下錯誤："
          render :edit, status: :unprocessable_entity 
        }
        format.json { render json: @nursing_record.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /nursing_records/1 or /nursing_records/1.json
  def destroy
    @nursing_record.destroy!

    respond_to do |format|
      format.html { redirect_to nursing_records_url, notice: "護理記錄已成功刪除。" }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_nursing_record
      @nursing_record = NursingRecord.find(params[:id])
    end
    
    def set_bed
      @bed = Bed.find(params[:bed_id]) if params[:bed_id].present?
    end

    # Only allow a list of trusted parameters through.
    def nursing_record_params
      params.require(:nursing_record).permit(
        :bed_id, :patient_id, :check_time, :nurse_name, :notes,
        :record_type, :vital_signs, :medication_given, :injection_given,
        :treatment_given, :patient_condition_good, :special_notes
      )
    end
end 