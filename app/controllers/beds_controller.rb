class BedsController < ApplicationController
  before_action :set_bed, only: %i[ show edit update destroy ]

  # GET /beds or /beds.json
  def index
    @beds = Bed.includes(:room, :patient).order(:bed_number)
  end

  # GET /beds/1 or /beds/1.json
  def show
  end

  # GET /beds/new
  def new
    @bed = Bed.new
    @bed.room_id = params[:room_id] if params[:room_id].present?
  end

  # GET /beds/1/edit
  def edit
  end

  # POST /beds or /beds.json
  def create
    @bed = Bed.new(bed_params)
    
    # 如果選擇了病人，自動將狀態設為已佔用
    if @bed.patient_id.present?
      @bed.status = 'occupied'
    end

    respond_to do |format|
      if @bed.save
        format.html { redirect_to @bed, notice: "病床已成功建立。" }
        format.json { render :show, status: :created, location: @bed }
      else
        format.html { 
          flash.now[:alert] = "建立病床失敗，請檢查以下錯誤："
          render :new, status: :unprocessable_entity 
        }
        format.json { render json: @bed.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /beds/1 or /beds/1.json
  def update
    # 如果選擇了病人，自動將狀態設為已佔用
    if bed_params[:patient_id].present?
      params[:bed][:status] = 'occupied'
    end
    
    respond_to do |format|
      if @bed.update(bed_params)
        format.html { redirect_to @bed, notice: "病床已成功更新。" }
        format.json { render :show, status: :ok, location: @bed }
      else
        format.html { 
          flash.now[:alert] = "更新病床失敗，請檢查以下錯誤："
          render :edit, status: :unprocessable_entity 
        }
        format.json { render json: @bed.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /beds/1 or /beds/1.json
  def destroy
    @bed.destroy!

    respond_to do |format|
      format.html { redirect_to beds_url, notice: "病床已成功刪除。" }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_bed
      @bed = Bed.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def bed_params
      params.require(:bed).permit(
        :bed_number, :room_id, :status, :patient_id,
        :admission_date, :discharge_date, :diagnosis,
        :doctor_name, :nurse_name, :notes
      )
    end
end 