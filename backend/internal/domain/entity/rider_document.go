package entity

import (
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/infrastructure/database"
	"github.com/vimudakorn/ku-food-delivery-and-pick-up/internal/shared/types"
)

type RiderDocument struct {
	database.BaseEntity
	RiderDocumentID int64                 `gorm:"primaryKey;autoIncrement"`
	RiderID         int64                 `gorm:"not null;index"`
	DocumentType    types.RiderDocumentType `gorm:"type:varchar(50);not null;index"`
	FilePath        string                `gorm:"not null"`

	Rider *Rider `gorm:"foreignKey:RiderID;references:RiderID"`
}
