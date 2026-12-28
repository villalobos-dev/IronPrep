/// The kinds of reminders. Android shows each one as a channel, which the user
/// can mute in the system settings.
enum ReminderType {
  // The order sets the notification ids, so add new types at the end only.
  restTimer('rest_timer', 'Rest timer'),
  tupper('tuppers', 'Tuppers to eat');

  const ReminderType(this.channelId, this.channelName);

  final String channelId;
  final String channelName;

  static const _maxTypes = 10;

  /// A number that no other type uses. [id] is the id of the caller's own
  /// object, for example of a tupper.
  int notificationId(int id) => id * _maxTypes + index;
}
