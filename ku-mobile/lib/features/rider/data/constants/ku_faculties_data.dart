/// Static list of Kasetsart University faculties and departments.
/// Used in rider registration form (no API call).
class KuFacultiesData {
  KuFacultiesData._();

  static const String university = 'Kasetsart University';

  static const List<FacultyItem> faculties = [
    FacultyItem(
      facultyName: 'คณะเกษตร',
      departments: [
        'กีฏวิทยา',
        'โรคพืช',
        'ปฐพีวิทยา',
        'พืชไร่นา',
        'พืชสวน',
        'สัตวบาล',
        'ส่งเสริมและสื่อสารเกษตร',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะวิศวกรรมศาสตร์',
      departments: [
        'วิศวกรรมคอมพิวเตอร์',
        'วิศวกรรมไฟฟ้า',
        'วิศวกรรมเครื่องกล',
        'วิศวกรรมเคมี',
        'วิศวกรรมโยธา',
        'วิศวกรรมสิ่งแวดล้อม',
        'วิศวกรรมการบินและอวกาศ',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะบริหารธุรกิจ',
      departments: [
        'การบัญชี',
        'การเงิน',
        'การจัดการ',
        'การตลาด',
        'การจัดการการดำเนินงาน',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะวิทยาศาสตร์',
      departments: [
        'คณิตศาสตร์',
        'เคมี',
        'ฟิสิกส์',
        'ชีววิทยา',
        'จุลชีววิทยา',
        'สถิติ',
        'วิทยาการคอมพิวเตอร์',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะมนุษยศาสตร์',
      departments: [
        'ภาษาไทย',
        'ภาษาอังกฤษ',
        'ภาษาญี่ปุ่น',
        'ภาษาจีน',
        'การท่องเที่ยวและการโรงแรม',
        'สื่อสารมวลชน',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะสังคมศาสตร์',
      departments: [
        'นิติศาสตร์',
        'รัฐศาสตร์และรัฐประศาสนศาสตร์',
        'จิตวิทยา',
        'ภูมิศาสตร์',
        'ประวัติศาสตร์',
        'สังคมวิทยาและมานุษยวิทยา',
      ],
    ),
    FacultyItem(facultyName: 'คณะแพทยศาสตร์', departments: ['แพทยศาสตร์']),
    FacultyItem(facultyName: 'คณะพยาบาลศาสตร์', departments: ['พยาบาลศาสตร์']),
    FacultyItem(
      facultyName: 'คณะเภสัชศาสตร์',
      departments: ['เภสัชกรรมอุตสาหการ', 'การบริบาลทางเภสัชกรรม'],
    ),
    FacultyItem(
      facultyName: 'คณะเศรษฐศาสตร์',
      departments: [
        'เศรษฐศาสตร์',
        'เศรษฐศาสตร์เกษตรและทรัพยากร',
        'เศรษฐศาสตร์สหกรณ์',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะอุตสาหกรรมเกษตร',
      departments: [
        'เทคโนโลยีการบรรจุและวัสดุ',
        'เทคโนโลยีชีวภาพ',
        'วิทยาศาสตร์และเทคโนโลยีการอาหาร',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะประมง',
      departments: [
        'การจัดการประมง',
        'ชีววิทยาประมง',
        'ผลิตภัณฑ์ประมง',
        'เพาะเลี้ยงสัตว์น้ำ',
      ],
    ),
    FacultyItem(
      facultyName: 'คณะวนศาสตร์',
      departments: ['วนศาสตร์', 'เทคโนโลยีผลิตภัณฑ์ไม้'],
    ),
  ];
}

class FacultyItem {
  const FacultyItem({required this.facultyName, required this.departments});

  final String facultyName;
  final List<String> departments;
}
