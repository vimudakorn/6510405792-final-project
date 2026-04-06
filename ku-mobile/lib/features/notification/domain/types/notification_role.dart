/// Role query value for `GET /api/v1/notification?role=...`, aligned with app shell.
enum NotificationRole {
  user,
  store,
  rider,
  admin;

  String get apiValue => switch (this) {
        NotificationRole.user => 'user',
        NotificationRole.store => 'store',
        NotificationRole.rider => 'rider',
        NotificationRole.admin => 'admin',
      };
}
