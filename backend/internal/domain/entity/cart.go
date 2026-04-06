package entity

import (
	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type Cart struct {
	database.BaseEntity
	CartID int64 `gorm:"primaryKey;autoIncrement"`

	ProfileID uuid.UUID `gorm:"type:uuid;index"`
	Profile   Profile   `gorm:"foreignKey:ProfileID;references:ProfileID"`

	StoreID int64 `gorm:"not null;index"`
	Store   Store `gorm:"foreignKey:StoreID;references:StoreID"`

	OrderType   types.TransportType `gorm:"type:varchar(20);not null"`
	PaymentType types.PaymentType   `gorm:"type:varchar(20)"`

	// Address snapshot fields
	SnapshotContactName        string `gorm:"not null"`
	SnapshotContactPhoneNumber string `gorm:"not null"`
	SnapshotAddressName        string `gorm:"not null"`
	SnapshotAddressLine1       string `gorm:"not null"`
	SnapshotAddressLine2       *string
	SnapshotSubDistrict        string                  `gorm:"not null"`
	SnapshotDistrict           string                  `gorm:"not null"`
	SnapshotProvince           string                  `gorm:"not null"`
	SnapshotZipCode            string                  `gorm:"not null"`
	SnapshotLatitude           float64                 `gorm:"type:double precision;not null"`
	SnapshotLongitude          float64                 `gorm:"type:double precision;not null"`
	SnapshotLabel              *types.AddressLabelType `gorm:"type:varchar(20)"`
	SnapshotNote               *string

	Items []CartItem `gorm:"foreignKey:CartID;references:CartID"`
}
