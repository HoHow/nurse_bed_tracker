class RoomsController < ApplicationController
  before_action :set_room, only: %i[ show edit update destroy ]
  before_action :set_floor, only: %i[ new create ]

  # GET /rooms or /rooms.json
  def index
    @rooms = Room.all
  end

  # GET /rooms/1 or /rooms/1.json
  def show
    @beds = @room.beds
  end

  # GET /rooms/new
  def new
    @room = Room.new
    @room.floor = @floor if @floor
  end

  # GET /rooms/1/edit
  def edit
    @return_to = params[:return_to]
  end

  # POST /rooms or /rooms.json
  def create
    # 從參數中分離出return_to
    return_to = params[:room].delete(:return_to) if params[:room]
    
    @room = Room.new(room_params)
    
    respond_to do |format|
      if @room.save
        # 根據來源決定跳轉目標
        if @floor || return_to == 'floor'
          # 如果來自樓層頁面，跳轉回該樓層頁面
          floor_to_redirect = @floor || @room.floor
          format.html { redirect_to floor_path(floor_to_redirect), notice: "房間已成功建立。" }
        else
          # 否則跳轉到房間詳情頁面
          format.html { redirect_to @room, notice: "房間已成功建立。" }
        end
        format.json { render :show, status: :created, location: @room }
      else
        format.html do
          flash.now[:alert] = "建立房間失敗，請檢查以下錯誤："
          # 確保@floor變量被設置，以便在new頁面中使用
          @floor = Floor.find(@room.floor_id) if @room.floor_id
          render :new, status: :unprocessable_entity
        end
        format.json { render json: @room.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /rooms/1 or /rooms/1.json
  def update
    # 從參數中分離出return_to
    return_to = params[:room].delete(:return_to) if params[:room]
    
    respond_to do |format|
      if @room.update(room_params)
        # 根據來源決定跳轉目標
        if return_to == 'floor'
          # 如果指定返回樓層頁面
          format.html { redirect_to floor_path(@room.floor), notice: "房間已成功更新。" }
        else
          # 否則跳轉到房間詳情頁面
          format.html { redirect_to @room, notice: "房間已成功更新。" }
        end
        format.json { render :show, status: :ok, location: @room }
      else
        format.html do
          flash.now[:alert] = "更新房間失敗，請檢查以下錯誤："
          render :edit, status: :unprocessable_entity
        end
        format.json { render json: @room.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /rooms/1 or /rooms/1.json
  def destroy
    if @room.has_beds?
      respond_to do |format|
        format.html { redirect_to @room, alert: "無法刪除房間：該房間包含病床，請先移除所有病床。" }
        format.json { render json: { error: "Cannot delete room with beds" }, status: :unprocessable_entity }
      end
    else
      @room.destroy!
      respond_to do |format|
        format.html { redirect_to rooms_path, status: :see_other, notice: "房間已成功刪除。" }
        format.json { head :no_content }
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_room
      @room = Room.find(params[:id])
    end

    # Set floor for nested routes
    def set_floor
      if params[:floor_id].present?
        begin
          @floor = Floor.find(params[:floor_id])
        rescue ActiveRecord::RecordNotFound
          @floor = nil
        end
      else
        @floor = nil
      end
    end

    # Only allow a list of trusted parameters through.
    def room_params
      params.require(:room).permit(:room_number, :floor_id)
    end
end
