package entity

import (
	"time"

	"github.com/google/uuid"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type Order struct {
	database.BaseEntity
	OrderID   int64     `gorm:"primaryKey;autoIncrement"`
	ProfileID uuid.UUID `gorm:"type:uuid;index"`
	StoreID     int64
	RiderID     *int64                // nil when no rider has accepted yet
	OrderType   types.TransportType   `gorm:"not null"`
	TotalPrice  float64               `gorm:"type:decimal(10,2)"`
	Status      types.OrderStatusType `gorm:"type:varchar(20);not null;default:'pending'"`
	CompletedAt *time.Time            `gorm:"index"` // set when status becomes completed (for review window)
	PaymentType types.PaymentType     `gorm:"not null"`

	Items []OrderItem `gorm:"foreignKey:OrderID"`

	Store   *Store   `gorm:"foreignKey:StoreID;references:StoreID"`
	Profile *Profile `gorm:"foreignKey:ProfileID;references:ProfileID"`
	Rider   *Rider   `gorm:"foreignKey:RiderID;references:RiderID"`

	TransportPrice *float64 `gorm:"type:decimal(10,2)"`

	SnapshotStoreName        string
	SnapshotStoreAddress     string
	SnapshotStorePhoneNumber string

	SnapshotCustomerName         string
	SnapshotCustomerPhoneNumber  string
	SnapshotCustomerAddress      string
	SnapshotCustomerAddressName  string 
	SnapshotAddressNote          *string
	SnapshotCustomerLatitude     float64
	SnapshotCustomerLongitude    float64
}
