package model

// Export row models (projection) used for analytics/training exports.
// These are not domain entities; they are shaped for data pipelines.
//
// Note: We intentionally include Parquet struct tags here to avoid duplicating
// "parquet schema structs" in the serializer layer.

// created_at is encoded as epoch millis (INT64 + TIMESTAMP_MILLIS).
type OrderExportRow struct {
	OrderID    int64   `parquet:"name=order_id, type=INT64"`
	UserID     string  `parquet:"name=user_id, type=BYTE_ARRAY, convertedtype=UTF8, encoding=PLAIN_DICTIONARY"`
	StoreID    int64   `parquet:"name=store_id, type=INT64"`
	CreatedAt  int64   `parquet:"name=created_at, type=INT64, convertedtype=TIMESTAMP_MILLIS"`
	TotalPrice float64 `parquet:"name=total_price, type=DOUBLE"`
	Status     string  `parquet:"name=status, type=BYTE_ARRAY, convertedtype=UTF8, encoding=PLAIN_DICTIONARY"`
}

type OrderItemExportRow struct {
	OrderItemID     int64   `parquet:"name=order_item_id, type=INT64"`
	OrderID         int64   `parquet:"name=order_id, type=INT64"`
	MenuID          int64   `parquet:"name=menu_id, type=INT64"`
	Quantity        int64   `parquet:"name=quantity, type=INT64"`
	PriceAtPurchase float64 `parquet:"name=price_at_purchase, type=DOUBLE"`
}

// date_of_birth is encoded as YYYY-MM-DD string (optional).
type UserExportRow struct {
	UserID      string  `parquet:"name=user_id, type=BYTE_ARRAY, convertedtype=UTF8, encoding=PLAIN_DICTIONARY"`
	Gender      *string `parquet:"name=gender, type=BYTE_ARRAY, convertedtype=UTF8, repetitiontype=OPTIONAL, encoding=PLAIN_DICTIONARY"`
	DateOfBirth *string `parquet:"name=date_of_birth, type=BYTE_ARRAY, convertedtype=UTF8, repetitiontype=OPTIONAL"`
}

type MenuExportRow struct {
	MenuID       int64   `parquet:"name=menu_id, type=INT64"`
	StoreID      int64   `parquet:"name=store_id, type=INT64"`
	Name         string  `parquet:"name=name, type=BYTE_ARRAY, convertedtype=UTF8"`
	Price        float64 `parquet:"name=price, type=DOUBLE"`
	CategoryName *string `parquet:"name=category_name, type=BYTE_ARRAY, convertedtype=UTF8, repetitiontype=OPTIONAL, encoding=PLAIN_DICTIONARY"`
	IsActive     bool    `parquet:"name=is_active, type=BOOLEAN"`
}

type StoreExportRow struct {
	StoreID   int64    `parquet:"name=store_id, type=INT64"`
	Latitude  float64  `parquet:"name=latitude, type=DOUBLE"`
	Longitude float64  `parquet:"name=longitude, type=DOUBLE"`
	Rating    *float64 `parquet:"name=rating, type=DOUBLE, repetitiontype=OPTIONAL"`
}

