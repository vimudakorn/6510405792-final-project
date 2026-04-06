// Mock Type Classes
class StoreType {
  final String value;
  const StoreType(this.value);
  static const StoreType restaurant = StoreType('RESTAURANT');
}

class StoreStatus {
  final String value;
  const StoreStatus(this.value);
  static const StoreStatus open = StoreStatus('OPEN');
  static const StoreStatus closed = StoreStatus('CLOSED');
}

// *** Update to match new Golang structure ***
class OpenTimeResponse {
  final int dayOfWeek; // 1=Monday, 7=Sunday
  final String openTime; // String instead of *time.Time for easier Mock
  final String closeTime; // String instead of *time.Time for easier Mock

  const OpenTimeResponse(this.dayOfWeek, this.openTime, this.closeTime);
}

// *** Update to match new Golang structure ***
class StoreCategoriesResponse {
  final int storeCategoryID;
  final String storeCategoryName;
  final String? storeCategoryDesc; // String? (Nullable) instead of *string

  const StoreCategoriesResponse({
    required this.storeCategoryID,
    required this.storeCategoryName,
    this.storeCategoryDesc,
  });
}

// Mock data for featured restaurants (10 stores)
final List<Map<String, dynamic>> featuredRestaurants = [
  {
    'store_id': 101,
    'store_name': 'ร้านน้องอ้วนเบลล่า',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_1.jpg',
    'address': '299/1 ซอยสุขุมวิท 40',
    'latitude': 13.7258,
    'longitude': 100.5701,
    'phone_number': '091-234-5678',
    'open_times': [
      const OpenTimeResponse(1, '10:00:00Z', '22:00:00Z'), // Day 1 = Monday
    ],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 1,
        storeCategoryName: 'อาหารญี่ปุ่น',
        storeCategoryDesc: 'เมนูซูชิและซาชิมิ',
      ),
      const StoreCategoriesResponse(
        storeCategoryID: 5,
        storeCategoryName: 'เครื่องดื่ม',
      ), // categoryDesc is null
    ],
    'rating': 4.7,
    'reviews_count': 999,
  },
  {
    'store_id': 102,
    'store_name': 'ร้านพี่เจสุดน่ารัก',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_2.jpg',
    'address': '123/4 ถนนพหลโยธิน',
    'latitude': 13.7563,
    'longitude': 100.5018,
    'phone_number': '092-345-6789',
    'open_times': [const OpenTimeResponse(1, '11:00:00Z', '21:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 2,
        storeCategoryName: 'ของหวาน',
      ),
      const StoreCategoriesResponse(
        storeCategoryID: 6,
        storeCategoryName: 'กาแฟ',
        storeCategoryDesc: 'เน้นกาแฟสดและดริป',
      ),
    ],
    'rating': 4.5,
    'reviews_count': 150,
  },
  {
    'store_id': 103,
    'store_name': 'ก๋วยเตี๋ยวเรือปากน้ำ',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_3.jpg',
    'address': '777 ลาดพร้าว 112',
    'latitude': 13.8050,
    'longitude': 100.6050,
    'phone_number': '093-456-7890',
    'open_times': [const OpenTimeResponse(1, '09:00:00Z', '18:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 3,
        storeCategoryName: 'อาหารไทย',
      ),
    ],
    'rating': 4.8,
    'reviews_count': 2345,
  },
  {
    'store_id': 104,
    'store_name': 'ชาบูอินดี้ พรีเมี่ยม',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_4.jpg',
    'address': '10/5 ถนนรัชดาภิเษก',
    'latitude': 13.7800,
    'longitude': 100.5600,
    'phone_number': '094-567-8901',
    'open_times': [const OpenTimeResponse(1, '17:00:00Z', '23:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 4,
        storeCategoryName: 'สุกี้/ชาบู',
      ),
    ],
    'rating': 4.6,
    'reviews_count': 890,
  },
  {
    'store_id': 105,
    'store_name': 'ส้มตำแซ่บนัว (ปิดวันจันทร์)',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.closed,
    'store_image_path': 'assets/images/restaurant_5.jpg',
    'address': '555 พุทธมณฑลสาย 1',
    'latitude': 13.7300,
    'longitude': 100.3500,
    'phone_number': '095-678-9012',
    'open_times': [
      const OpenTimeResponse(2, '10:00:00Z', '20:00:00Z'), // Day 2 = Tuesday
    ],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 3,
        storeCategoryName: 'อาหารไทย',
      ),
      const StoreCategoriesResponse(
        storeCategoryID: 7,
        storeCategoryName: 'อีสาน',
        storeCategoryDesc: 'รสจัดจ้าน ส้มตำ ลาบ น้ำตก',
      ),
    ],
    'rating': 4.2,
    'reviews_count': 450,
  },
  {
    'store_id': 106,
    'store_name': 'Pizza Corner',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_6.jpg',
    'address': '88/2 ถนนพระราม 9',
    'latitude': 13.7450,
    'longitude': 100.6200,
    'phone_number': '096-789-0123',
    'open_times': [const OpenTimeResponse(1, '10:00:00Z', '22:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 8,
        storeCategoryName: 'อาหารอิตาเลียน',
        storeCategoryDesc: 'พิซซ่าเตาถ่าน',
      ),
    ],
    'rating': 4.4,
    'reviews_count': 670,
  },
  {
    'store_id': 107,
    'store_name': 'Mr. Dessert (ขนมหวาน)',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_7.jpg',
    'address': '222 สยามสแควร์',
    'latitude': 13.7460,
    'longitude': 100.5340,
    'phone_number': '097-890-1234',
    'open_times': [const OpenTimeResponse(1, '13:00:00Z', '23:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 2,
        storeCategoryName: 'ของหวาน',
      ),
      const StoreCategoriesResponse(
        storeCategoryID: 9,
        storeCategoryName: 'เบเกอรี่',
      ),
    ],
    'rating': 4.9,
    'reviews_count': 5500,
  },
  {
    'store_id': 108,
    'store_name': 'ร้านกาแฟสายเข้ม',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_8.jpg',
    'address': '456 ถนนสีลม',
    'latitude': 13.7290,
    'longitude': 100.5300,
    'phone_number': '098-901-2345',
    'open_times': [const OpenTimeResponse(1, '07:00:00Z', '19:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 6,
        storeCategoryName: 'กาแฟ',
        storeCategoryDesc: 'Specialty Coffee',
      ),
    ],
    'rating': 4.3,
    'reviews_count': 320,
  },
  {
    'store_id': 109,
    'store_name': 'บาร์บีคิวปาร์ตี้',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_9.jpg',
    'address': '99/9 เอกมัย',
    'latitude': 13.7200,
    'longitude': 100.5850,
    'phone_number': '099-012-3456',
    'open_times': [const OpenTimeResponse(1, '16:00:00Z', '22:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 10,
        storeCategoryName: 'ปิ้งย่าง/BBQ',
      ),
    ],
    'rating': 4.6,
    'reviews_count': 750,
  },
  {
    'store_id': 110,
    'store_name': 'สลัดสุขภาพใจ',
    'store_type': StoreType.restaurant,
    'store_status': StoreStatus.open,
    'store_image_path': 'assets/images/restaurant_10.jpg',
    'address': '333 อโศก',
    'latitude': 13.7350,
    'longitude': 100.5650,
    'phone_number': '081-234-5678',
    'open_times': [const OpenTimeResponse(1, '08:00:00Z', '20:00:00Z')],
    'store_category_assignment': [
      const StoreCategoriesResponse(
        storeCategoryID: 11,
        storeCategoryName: 'อาหารสุขภาพ',
        storeCategoryDesc: 'เน้น Plant-based',
      ),
    ],
    'rating': 4.9,
    'reviews_count': 1200,
  },
];
