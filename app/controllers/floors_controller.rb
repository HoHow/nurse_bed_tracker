class FloorsController < ApplicationController
  before_action :set_floor, only: %i[ show edit update destroy ]

  # GET /floors or /floors.json
  def index
    @floors = Floor.all
  end

  # GET /floors/1 or /floors/1.json
  def show
    @rooms = @floor.rooms.includes(:beds)
  end

  # GET /floors/new
  def new
    @floor = Floor.new
  end

  # GET /floors/1/edit
  def edit
  end

  # POST /floors or /floors.json
  def create
    @floor = Floor.new(floor_params)

    respond_to do |format|
      if @floor.save
        format.html { redirect_to @floor, notice: "樓層已成功建立。" }
        format.json { render :show, status: :created, location: @floor }
      else
        format.html { 
          flash.now[:alert] = "建立樓層失敗，請檢查以下錯誤："
          render :new, status: :unprocessable_entity 
        }
        format.json { render json: @floor.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /floors/1 or /floors/1.json
  def update
    respond_to do |format|
      if @floor.update(floor_params)
        format.html { redirect_to @floor, notice: "樓層已成功更新。" }
        format.json { render :show, status: :ok, location: @floor }
      else
        format.html { 
          flash.now[:alert] = "更新樓層失敗，請檢查以下錯誤："
          render :edit, status: :unprocessable_entity 
        }
        format.json { render json: @floor.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /floors/1 or /floors/1.json
  def destroy
    if @floor.has_beds?
      respond_to do |format|
        format.html { redirect_to @floor, alert: "無法刪除樓層：該樓層包含病床，請先移除所有病床。" }
        format.json { render json: { error: "Cannot delete floor with beds" }, status: :unprocessable_entity }
      end
    else
      @floor.destroy!
      respond_to do |format|
        format.html { redirect_to floors_path, status: :see_other, notice: "樓層已成功刪除。" }
        format.json { head :no_content }
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_floor
      @floor = Floor.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def floor_params
      params.require(:floor).permit(:name, :usage)
    end
end
