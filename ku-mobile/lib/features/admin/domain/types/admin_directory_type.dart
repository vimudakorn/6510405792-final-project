enum AdminDirectoryType {
  user,
  rider,
  store,
  admin;

  String get label {
    switch (this) {
      case AdminDirectoryType.user:
        return 'ผู้ใช้';
      case AdminDirectoryType.rider:
        return 'ไรเดอร์';
      case AdminDirectoryType.store:
        return 'ร้านค้า';
      case AdminDirectoryType.admin:
        return 'พนักงาน';
    }
  }
}
