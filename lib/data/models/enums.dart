// Enums shared by all models. JSON values are snake_case strings (proposed contract).

enum TransactionType {
  fund('fund'),
  withdraw('withdraw'),
  votePayment('vote_payment'),
  pollEarnings('poll_earnings'),
  refund('refund');

  const TransactionType(this.json);

  final String json;

  static TransactionType fromJson(String value) {
    return TransactionType.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown TransactionType: $value'),
    );
  }
}

enum TransactionStatus {
  pending('pending'),
  successful('successful'),
  failed('failed'),
  reversed('reversed');

  const TransactionStatus(this.json);

  final String json;

  static TransactionStatus fromJson(String value) {
    return TransactionStatus.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown TransactionStatus: $value'),
    );
  }
}

enum PaymentStatus {
  pending('pending'),
  successful('successful'),
  failed('failed');

  const PaymentStatus(this.json);

  final String json;

  static PaymentStatus fromJson(String value) {
    return PaymentStatus.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown PaymentStatus: $value'),
    );
  }
}

enum PollStatus {
  open('open'),
  closed('closed'),
  cancelled('cancelled');

  const PollStatus(this.json);

  final String json;

  static PollStatus fromJson(String value) {
    return PollStatus.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown PollStatus: $value'),
    );
  }
}

enum VoteType {
  free('free'),
  paid('paid');

  const VoteType(this.json);

  final String json;

  static VoteType fromJson(String value) {
    return VoteType.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown VoteType: $value'),
    );
  }
}

enum PollTargetType {
  group('group'),
  space('space');

  const PollTargetType(this.json);

  final String json;

  static PollTargetType fromJson(String value) {
    return PollTargetType.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown PollTargetType: $value'),
    );
  }
}

enum InvitationStatus {
  pending('pending'),
  accepted('accepted'),
  declined('declined'),
  cancelled('cancelled');

  const InvitationStatus(this.json);

  final String json;

  static InvitationStatus fromJson(String value) {
    return InvitationStatus.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown InvitationStatus: $value'),
    );
  }
}

enum RsvpStatus {
  going('going'),
  maybe('maybe'),
  notGoing('not_going');

  const RsvpStatus(this.json);

  final String json;

  static RsvpStatus fromJson(String value) {
    return RsvpStatus.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown RsvpStatus: $value'),
    );
  }
}

enum GroupRole {
  owner('owner'),
  admin('admin'),
  member('member');

  const GroupRole(this.json);

  final String json;

  static GroupRole fromJson(String value) {
    return GroupRole.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown GroupRole: $value'),
    );
  }
}

enum SpaceRole {
  owner('owner'),
  admin('admin'),
  follower('follower');

  const SpaceRole(this.json);

  final String json;

  static SpaceRole fromJson(String value) {
    return SpaceRole.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown SpaceRole: $value'),
    );
  }
}

enum GroupPrivacy {
  public('public'),
  private('private');

  const GroupPrivacy(this.json);

  final String json;

  static GroupPrivacy fromJson(String value) {
    return GroupPrivacy.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown GroupPrivacy: $value'),
    );
  }
}

enum SpaceVisibility {
  public('public'),
  controlled('controlled');

  const SpaceVisibility(this.json);

  final String json;

  static SpaceVisibility fromJson(String value) {
    return SpaceVisibility.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown SpaceVisibility: $value'),
    );
  }
}

enum GroupPermissionLevel {
  admins('admins'),
  allMembers('all_members');

  const GroupPermissionLevel(this.json);

  final String json;

  static GroupPermissionLevel fromJson(String value) {
    return GroupPermissionLevel.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown GroupPermissionLevel: $value'),
    );
  }
}

enum ReportTargetType {
  user('user'),
  group('group'),
  space('space'),
  post('post'),
  poll('poll'),
  message('message');

  const ReportTargetType(this.json);

  final String json;

  static ReportTargetType fromJson(String value) {
    return ReportTargetType.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown ReportTargetType: $value'),
    );
  }
}

enum ReportReason {
  spam('spam'),
  harassment('harassment'),
  hateOrAbuse('hate_or_abuse'),
  inappropriate('inappropriate'),
  scam('scam'),
  other('other');

  const ReportReason(this.json);

  final String json;

  static ReportReason fromJson(String value) {
    return ReportReason.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown ReportReason: $value'),
    );
  }
}

enum NotificationTargetType {
  groupInvite('group_invite'),
  groupChat('group_chat'),
  poll('poll'),
  event('event'),
  post('post'),
  person('person'),
  transaction('transaction');

  const NotificationTargetType(this.json);

  final String json;

  static NotificationTargetType fromJson(String value) {
    return NotificationTargetType.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown NotificationTargetType: $value'),
    );
  }
}

enum MessageType {
  text('text'),
  attachment('attachment'),
  poll('poll'),
  event('event'),
  system('system');

  const MessageType(this.json);

  final String json;

  static MessageType fromJson(String value) {
    return MessageType.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown MessageType: $value'),
    );
  }
}

enum AttachmentType {
  image('image'),
  video('video'),
  file('file');

  const AttachmentType(this.json);

  final String json;

  static AttachmentType fromJson(String value) {
    return AttachmentType.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown AttachmentType: $value'),
    );
  }
}

enum ProfileDiscoverability {
  everyone('everyone'),
  followersOnly('followers_only'),
  nobody('nobody');

  const ProfileDiscoverability(this.json);

  final String json;

  static ProfileDiscoverability fromJson(String value) {
    return ProfileDiscoverability.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown ProfileDiscoverability: $value'),
    );
  }
}

enum InvitePermission {
  everyone('everyone'),
  followersOnly('followers_only'),
  nobody('nobody');

  const InvitePermission(this.json);

  final String json;

  static InvitePermission fromJson(String value) {
    return InvitePermission.values.firstWhere(
      (e) => e.json == value,
      orElse: () => throw FormatException('Unknown InvitePermission: $value'),
    );
  }
}
