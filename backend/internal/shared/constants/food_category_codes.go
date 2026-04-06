package constants

// Success
const (
	MsgFoodCategoryCreatedSuccess = "สร้างประเภทอาหารสำเร็จ"
	MsgFoodCategoryUpdatedSuccess = "แก้ไขประเภทอาหารสำเร็จ"
	MsgFoodCategoryDeletedSuccess = "ลบประเภทอาหารสำเร็จ"
)

// Fail / Error
const (
	MsgFoodCategoryNotFound    = "ไม่พบประเภทอาหารนี้"
	MsgFoodCategoryCannotFound = "ไม่สามารถค้นหาประเภทอาหารได้"

	MsgInvalidFoodCategoryID = "ประเภทอาหารไม่อยู่ในรูปแบบที่กำหนด"

	MsgFoodCategoryCreatedFail = "สร้างประเภทอาหารไม่สำเร็จ"
	MsgFoodCategoryUpdatedFail = "แก้ไขประเภทอาหารไม่สำเร็จ"
	MsgFoodCategoryDeletedFail = "ลบประเภทอาหารไม่สำเร็จ"

	MsgFindFoodCategoriesFailed = "ไม่สามารถค้นหารายการประเภทอาหารได้"
	MsgFoodCategoryAlreadyExist = "พบประเภทอาหารนี้อยู่แล้ว"

	// discount validation (from your input)
	MsgDiscountInvalid     = "ราคาส่วนลดต้องไม่น้อยกว่า 0"
	MsgDiscountUnavaliable = "ราคาส่วนลดต้องไม่มากกว่าราคาขาย"

	MsgFoodCategoryNameIsInvalid = "ชื่อประเภทอาหารไม่อยู่ในรูปแบบที่กำหนด"
)
