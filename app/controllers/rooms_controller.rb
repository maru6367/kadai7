class RoomsController < ApplicationController

  protect_from_forgery except: [:upload_photo]

  before_action :set_room, except: [:index, :new, :create]
  before_action :authenticate_user!, except: [:show]
  before_action :is_authorised, only: [:listing, :pricing, :description, :photo_upload, :amenities, :location, :update]

  def index
     @rooms = Room.all
  end
  def new
    @room = current_user.rooms.build
  end
  def create
    @room = current_user.rooms.build(room_params)
    if @room.save
      redirect_to listing_room_path(@room), notice: "保存しました。"
    else
      flash[:alert] = "問題が発生しました。"
      render :new
    end
  end
  def show
    @photos = @room.photos
    @i = 0
    @guest_reviews = @room.guest_reviews

  end
  def listing
  end
  def pricing
  end
  def description
  end
  def photo_upload
  end
  def amenities
  end
  def location
  end
  def update
    new_params = room_params



    if @room.update(new_params)
    if params[:room][:active] == "true"
      redirect_to root_path, notice: "部屋を公開しました"
    else
      # どのバーから来たかを判断して戻る先を変える
      case params[:return_to]
      when "pricing"
        redirect_to pricing_room_path(@room), notice: "保存しました"
      when "location"
        redirect_to location_room_path(@room), notice: "保存しました"
      else
        redirect_to listing_room_path(@room), notice: "保存しました"
      end
    end
  else
    flash.now[:alert] = "問題が発生しました。"
    render action: params[:return_to]  # 料金画面なら :pricing など
  end
end

  def upload_photo
    @room.photos.attach(params[:file])
    render json: { success: true }
  end
  def delete_photo
    @image = ActiveStorage::Attachment.find(params[:photo_id])
    @image.purge
    redirect_to photo_upload_room_path(@room)
  end


  # 予約 開始日のAJAX処理
  def preload
    today = Date.today
    reservations = @room.reservations.where("start_date >= ? OR end_date >= ?", today, today)
    render json: reservations
  end
  #　予約 終了日のAJAX処理
  def preview
    start_date = Date.parse(params[:start_date])
    end_date = Date.parse(params[:end_date])
    output = {
      conflict: is_conflict(start_date, end_date, @room)
    }
    render json: output
  end


  private
  def set_room
    @room = Room.find(params[:id])
  end
  def room_params
    params.require(:room).permit(:home_type, :room_type, :accommodate, :bed_room, :bath_room, :listing_name, :summary, :address, :is_tv, :is_kitchen, :is_air, :is_heating, :is_internet, :price, :active ,:description )
  end

  def is_authorised
      redirect_to root_path, alert: "権限がありません。" unless current_user.id == @room.user_id
    end
    
    def is_ready_room
      !@room.active && !@room.price.blank? && !@room.listing_name.blank? && !@room.photos.blank? && !@room.address.blank?
  end

  # 予約　プライベートメソッド
    def is_conflict(start_date, end_date, room)
      check = room.reservations.where("? < start_date AND end_date < ?", start_date, end_date)
      check.size > 0? true : false
    end

end
