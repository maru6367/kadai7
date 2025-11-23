class Room < ApplicationRecord
  belongs_to :user
  has_many :reservations
  has_many :guest_reviews
  has_many :reviews
  has_many_attached :photos
  has_rich_text :description



  after_validation if: :address_changed?
  validates :room_type, presence: true
  validates :accommodate, presence: true
  validates :bed_room, presence: true
  validates :bath_room, presence: true
  
 

  with_options if: :active? do
    validates :price,  presence: true,  numericality: { greater_than: 0 }
    validates :listing_name, presence: true
    validates :address,      presence: true
    validate  :must_have_photos, on: :update

  end

  validate :price_must_be_positive_in_draft


  def average_rating
    guest_reviews.count == 0 ? 0 : guest_reviews.average(:stars).round(2).to_i
  end  
  def self.ransackable_attributes(auth_object = nil)
    ["accommodate", "active", "address", "bath_room", "bed_room", "created_at", "home_type", "id", "id_value", "is_air", "is_heating", "is_internet", "is_kitchen", "is_tv", "latitude", "listing_name", "longitude", "price", "room_type", "summary", "updated_at", "user_id"]
  end



  def must_have_photos
    if photos.blank?   # ここはあなたのアプリで写真の関連名が何か（photos / photo / images）で確認
      errors.add(:photos, "を少なくとも1枚アップロードしてください")
    end
  end

  def price_must_be_positive_in_draft
  # 公開(active=true)のときは、上の validates :price がチェックするのでここでは何もしない
  return if active?

  # 下書き(active=false)のときだけ、ここに来る
  if price.blank? || price.to_i <= 0
    errors.add(:price, "は1円以上にしてください")
  end
end
  

   


end