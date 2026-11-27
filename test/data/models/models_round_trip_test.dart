import 'package:flutter_test/flutter_test.dart';
import 'package:collabo/data/models/public_profile.dart';
import 'package:collabo/data/models/user.dart';
import 'package:collabo/data/models/auth_session.dart';
import 'package:collabo/data/models/group_streak.dart';
import 'package:collabo/data/models/group_permissions.dart';
import 'package:collabo/data/models/group_invite.dart';
import 'package:collabo/data/models/group.dart';
import 'package:collabo/data/models/group_member.dart';
import 'package:collabo/data/models/attachment.dart';
import 'package:collabo/data/models/reaction.dart';
import 'package:collabo/data/models/message.dart';
import 'package:collabo/data/models/poll_option.dart';
import 'package:collabo/data/models/poll.dart';
import 'package:collabo/data/models/poll_publish_preview.dart';
import 'package:collabo/data/models/vote_quote.dart';
import 'package:collabo/data/models/vote_receipt.dart';
import 'package:collabo/data/models/event.dart';
import 'package:collabo/data/models/bank.dart';
import 'package:collabo/data/models/bank_account.dart';
import 'package:collabo/data/models/wallet_balance.dart';
import 'package:collabo/data/models/funding_status.dart';
import 'package:collabo/data/models/transaction.dart';
import 'package:collabo/data/models/space.dart';
import 'package:collabo/data/models/post.dart';
import 'package:collabo/data/models/comment.dart';
import 'package:collabo/data/models/app_notification.dart';
import 'package:collabo/data/models/notification_settings.dart';
import 'package:collabo/data/models/privacy_settings.dart';
import 'package:collabo/data/models/report.dart';
import 'package:collabo/data/models/poll_option_draft.dart';
import 'package:collabo/data/models/poll_draft.dart';
import 'package:collabo/data/models/enums.dart';
import 'package:collabo/data/models/paged.dart';

void main() {
  group('enums', () {
    test('TransactionType round trips', () {
      for (final v in TransactionType.values) {
        expect(TransactionType.fromJson(v.json), v);
      }
    });
    test('TransactionStatus round trips', () {
      for (final v in TransactionStatus.values) {
        expect(TransactionStatus.fromJson(v.json), v);
      }
    });
    test('PaymentStatus round trips', () {
      for (final v in PaymentStatus.values) {
        expect(PaymentStatus.fromJson(v.json), v);
      }
    });
    test('PollStatus round trips', () {
      for (final v in PollStatus.values) {
        expect(PollStatus.fromJson(v.json), v);
      }
    });
    test('VoteType round trips', () {
      for (final v in VoteType.values) {
        expect(VoteType.fromJson(v.json), v);
      }
    });
    test('PollTargetType round trips', () {
      for (final v in PollTargetType.values) {
        expect(PollTargetType.fromJson(v.json), v);
      }
    });
    test('InvitationStatus round trips', () {
      for (final v in InvitationStatus.values) {
        expect(InvitationStatus.fromJson(v.json), v);
      }
    });
    test('RsvpStatus round trips', () {
      for (final v in RsvpStatus.values) {
        expect(RsvpStatus.fromJson(v.json), v);
      }
    });
    test('GroupRole round trips', () {
      for (final v in GroupRole.values) {
        expect(GroupRole.fromJson(v.json), v);
      }
    });
    test('SpaceRole round trips', () {
      for (final v in SpaceRole.values) {
        expect(SpaceRole.fromJson(v.json), v);
      }
    });
    test('GroupPrivacy round trips', () {
      for (final v in GroupPrivacy.values) {
        expect(GroupPrivacy.fromJson(v.json), v);
      }
    });
    test('SpaceVisibility round trips', () {
      for (final v in SpaceVisibility.values) {
        expect(SpaceVisibility.fromJson(v.json), v);
      }
    });
    test('GroupPermissionLevel round trips', () {
      for (final v in GroupPermissionLevel.values) {
        expect(GroupPermissionLevel.fromJson(v.json), v);
      }
    });
    test('ReportTargetType round trips', () {
      for (final v in ReportTargetType.values) {
        expect(ReportTargetType.fromJson(v.json), v);
      }
    });
    test('ReportReason round trips', () {
      for (final v in ReportReason.values) {
        expect(ReportReason.fromJson(v.json), v);
      }
    });
    test('NotificationTargetType round trips', () {
      for (final v in NotificationTargetType.values) {
        expect(NotificationTargetType.fromJson(v.json), v);
      }
    });
    test('MessageType round trips', () {
      for (final v in MessageType.values) {
        expect(MessageType.fromJson(v.json), v);
      }
    });
    test('AttachmentType round trips', () {
      for (final v in AttachmentType.values) {
        expect(AttachmentType.fromJson(v.json), v);
      }
    });
    test('ProfileDiscoverability round trips', () {
      for (final v in ProfileDiscoverability.values) {
        expect(ProfileDiscoverability.fromJson(v.json), v);
      }
    });
    test('InvitePermission round trips', () {
      for (final v in InvitePermission.values) {
        expect(InvitePermission.fromJson(v.json), v);
      }
    });
  });

  group('models round trip JSON', () {
    test('PublicProfile', () {
      final json = <String, dynamic>{
  "id": "sample",
  "display_name": "sample",
  "username": "sample",
  "photo": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "bio": "sample",
  "interests": [
    "sample"
  ],
  "follower_count": 1,
  "following_count": 1,
  "is_followed_by_me": true
};
      expect(PublicProfile.fromJson(json).toJson(), equals(json));
    });
    test('User', () {
      final json = <String, dynamic>{
  "id": "sample",
  "phone_number": "sample",
  "display_name": "sample",
  "username": "sample",
  "photo": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "bio": "sample",
  "interests": [
    "sample"
  ],
  "follower_count": 1,
  "following_count": 1,
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(User.fromJson(json).toJson(), equals(json));
    });
    test('AuthSession', () {
      final json = <String, dynamic>{
  "access_token": "sample",
  "refresh_token": "sample",
  "user": {
    "id": "sample",
    "phone_number": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "created_at": "2026-01-01T00:00:00.000Z"
  },
  "is_new_user": true
};
      expect(AuthSession.fromJson(json).toJson(), equals(json));
    });
    test('GroupStreak', () {
      final json = <String, dynamic>{
  "enabled": true,
  "current_count": 1,
  "timezone": "sample",
  "recent_active_days": [
    "2026-01-01T00:00:00.000Z"
  ]
};
      expect(GroupStreak.fromJson(json).toJson(), equals(json));
    });
    test('GroupPermissions', () {
      final json = <String, dynamic>{
  "who_can_invite": "admins",
  "who_can_post": "admins",
  "who_can_create_polls": "admins",
  "who_can_create_events": "admins"
};
      expect(GroupPermissions.fromJson(json).toJson(), equals(json));
    });
    test('GroupInvite', () {
      final json = <String, dynamic>{
  "id": "sample",
  "group_id": "sample",
  "group_name": "sample",
  "group_image": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "invitee": {
    "id": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "is_followed_by_me": true
  },
  "invited_by": {
    "id": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "is_followed_by_me": true
  },
  "status": "pending",
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(GroupInvite.fromJson(json).toJson(), equals(json));
    });
    test('Group', () {
      final json = <String, dynamic>{
  "id": "sample",
  "name": "sample",
  "description": "sample",
  "image": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "cover": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "privacy": "public",
  "member_count": 1,
  "my_role": "owner",
  "pending_invite": {
    "id": "sample",
    "group_id": "sample",
    "group_name": "sample",
    "group_image": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "invitee": {
      "id": "sample",
      "display_name": "sample",
      "username": "sample",
      "photo": {
        "url": "https://example.com/a.jpg",
        "mime_type": "image/jpeg",
        "name": "a.jpg",
        "size_bytes": 1,
        "width": 1,
        "height": 1
      },
      "bio": "sample",
      "interests": [
        "sample"
      ],
      "follower_count": 1,
      "following_count": 1,
      "is_followed_by_me": true
    },
    "invited_by": {
      "id": "sample",
      "display_name": "sample",
      "username": "sample",
      "photo": {
        "url": "https://example.com/a.jpg",
        "mime_type": "image/jpeg",
        "name": "a.jpg",
        "size_bytes": 1,
        "width": 1,
        "height": 1
      },
      "bio": "sample",
      "interests": [
        "sample"
      ],
      "follower_count": 1,
      "following_count": 1,
      "is_followed_by_me": true
    },
    "status": "pending",
    "created_at": "2026-01-01T00:00:00.000Z"
  },
  "streak": {
    "enabled": true,
    "current_count": 1,
    "timezone": "sample",
    "recent_active_days": [
      "2026-01-01T00:00:00.000Z"
    ]
  },
  "permissions": {
    "who_can_invite": "admins",
    "who_can_post": "admins",
    "who_can_create_polls": "admins",
    "who_can_create_events": "admins"
  },
  "notifications_muted": true,
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(Group.fromJson(json).toJson(), equals(json));
    });
    test('GroupMember', () {
      final json = <String, dynamic>{
  "profile": {
    "id": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "is_followed_by_me": true
  },
  "role": "owner",
  "joined_at": "2026-01-01T00:00:00.000Z"
};
      expect(GroupMember.fromJson(json).toJson(), equals(json));
    });
    test('Attachment', () {
      final json = <String, dynamic>{
  "id": "sample",
  "type": "image",
  "file": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "thumbnail": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  }
};
      expect(Attachment.fromJson(json).toJson(), equals(json));
    });
    test('Reaction', () {
      final json = <String, dynamic>{
  "emoji": "sample",
  "count": 1,
  "reacted_by_me": true
};
      expect(Reaction.fromJson(json).toJson(), equals(json));
    });
    test('Message', () {
      final json = <String, dynamic>{
  "id": "sample",
  "group_id": "sample",
  "sender_id": "sample",
  "sender": {
    "id": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "is_followed_by_me": true
  },
  "type": "text",
  "body": "sample",
  "created_at": "2026-01-01T00:00:00.000Z",
  "reply_to_message_id": "sample",
  "reactions": [
    {
      "emoji": "sample",
      "count": 1,
      "reacted_by_me": true
    }
  ],
  "attachments": [
    {
      "id": "sample",
      "type": "image",
      "file": {
        "url": "https://example.com/a.jpg",
        "mime_type": "image/jpeg",
        "name": "a.jpg",
        "size_bytes": 1,
        "width": 1,
        "height": 1
      },
      "thumbnail": {
        "url": "https://example.com/a.jpg",
        "mime_type": "image/jpeg",
        "name": "a.jpg",
        "size_bytes": 1,
        "width": 1,
        "height": 1
      }
    }
  ],
  "mentioned_user_ids": [
    "sample"
  ],
  "poll_id": "sample",
  "event_id": "sample"
};
      expect(Message.fromJson(json).toJson(), equals(json));
    });
    test('PollOption', () {
      final json = <String, dynamic>{
  "id": "sample",
  "text": "sample",
  "image": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "vote_count": 1,
  "vote_percentage": 12.5
};
      expect(PollOption.fromJson(json).toJson(), equals(json));
    });
    test('Poll', () {
      final json = <String, dynamic>{
  "id": "sample",
  "target_type": "group",
  "target_id": "sample",
  "creator_id": "sample",
  "question": "sample",
  "description": "sample",
  "main_image": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "options": [
    {
      "id": "sample",
      "text": "sample",
      "image": {
        "url": "https://example.com/a.jpg",
        "mime_type": "image/jpeg",
        "name": "a.jpg",
        "size_bytes": 1,
        "width": 1,
        "height": 1
      },
      "vote_count": 1,
      "vote_percentage": 12.5
    }
  ],
  "allows_multiple": true,
  "closes_at": "2026-01-01T00:00:00.000Z",
  "vote_type": "free",
  "price_per_vote": 1000,
  "fee_per_vote": 1000,
  "total_per_vote": 1000,
  "votes_per_user": 1,
  "total_votes": 1,
  "status": "open",
  "my_voted_option_ids": [
    "sample"
  ],
  "my_vote_count": 1,
  "can_edit": true,
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(Poll.fromJson(json).toJson(), equals(json));
    });
    test('PollPublishPreview', () {
      final json = <String, dynamic>{
  "price_per_vote": 1000,
  "fee_per_vote": 1000,
  "estimated_proceeds_per_vote": 1000
};
      expect(PollPublishPreview.fromJson(json).toJson(), equals(json));
    });
    test('VoteQuote', () {
      final json = <String, dynamic>{
  "poll_id": "sample",
  "option_ids": [
    "sample"
  ],
  "price": 1000,
  "fee": 1000,
  "total": 1000,
  "expires_at": "2026-01-01T00:00:00.000Z"
};
      expect(VoteQuote.fromJson(json).toJson(), equals(json));
    });
    test('VoteReceipt', () {
      final json = <String, dynamic>{
  "id": "sample",
  "poll_id": "sample",
  "option_ids": [
    "sample"
  ],
  "price": 1000,
  "fee": 1000,
  "total": 1000,
  "status": "pending",
  "reference": "sample",
  "created_at": "2026-01-01T00:00:00.000Z",
  "transaction_id": "sample"
};
      expect(VoteReceipt.fromJson(json).toJson(), equals(json));
    });
    test('Event', () {
      final json = <String, dynamic>{
  "id": "sample",
  "group_id": "sample",
  "group_name": "sample",
  "title": "sample",
  "description": "sample",
  "cover": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "starts_at": "2026-01-01T00:00:00.000Z",
  "ends_at": "2026-01-01T00:00:00.000Z",
  "location_text": "sample",
  "meeting_link": "sample",
  "attendance_limit": 1,
  "going_count": 1,
  "maybe_count": 1,
  "not_going_count": 1,
  "my_rsvp": "going",
  "creator_id": "sample",
  "can_edit": true
};
      expect(Event.fromJson(json).toJson(), equals(json));
    });
    test('Bank', () {
      final json = <String, dynamic>{
  "code": "sample",
  "name": "sample"
};
      expect(Bank.fromJson(json).toJson(), equals(json));
    });
    test('BankAccount', () {
      final json = <String, dynamic>{
  "bank_code": "sample",
  "bank_name": "sample",
  "account_number": "sample",
  "account_name": "sample"
};
      expect(BankAccount.fromJson(json).toJson(), equals(json));
    });
    test('WalletBalance', () {
      final json = <String, dynamic>{
  "available": 1000,
  "updated_at": "2026-01-01T00:00:00.000Z"
};
      expect(WalletBalance.fromJson(json).toJson(), equals(json));
    });
    test('FundingStatus', () {
      final json = <String, dynamic>{
  "reference": "sample",
  "status": "pending",
  "amount": 1000,
  "checkout_url": "sample",
  "updated_at": "2026-01-01T00:00:00.000Z"
};
      expect(FundingStatus.fromJson(json).toJson(), equals(json));
    });
    test('Transaction', () {
      final json = <String, dynamic>{
  "id": "sample",
  "type": "fund",
  "amount": 1000,
  "status": "pending",
  "reference": "sample",
  "created_at": "2026-01-01T00:00:00.000Z",
  "bank_account": {
    "bank_code": "sample",
    "bank_name": "sample",
    "account_number": "sample",
    "account_name": "sample"
  },
  "poll_id": "sample",
  "description": "sample"
};
      expect(Transaction.fromJson(json).toJson(), equals(json));
    });
    test('Space', () {
      final json = <String, dynamic>{
  "id": "sample",
  "name": "sample",
  "description": "sample",
  "category": "sample",
  "visibility": "public",
  "image": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "cover": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "follower_count": 1,
  "is_followed_by_me": true,
  "my_role": "owner",
  "comments_enabled": true,
  "admins": [
    {
      "id": "sample",
      "display_name": "sample",
      "username": "sample",
      "photo": {
        "url": "https://example.com/a.jpg",
        "mime_type": "image/jpeg",
        "name": "a.jpg",
        "size_bytes": 1,
        "width": 1,
        "height": 1
      },
      "bio": "sample",
      "interests": [
        "sample"
      ],
      "follower_count": 1,
      "following_count": 1,
      "is_followed_by_me": true
    }
  ],
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(Space.fromJson(json).toJson(), equals(json));
    });
    test('Post', () {
      final json = <String, dynamic>{
  "id": "sample",
  "space_id": "sample",
  "author": {
    "id": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "is_followed_by_me": true
  },
  "body": "sample",
  "images": [
    {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    }
  ],
  "reactions": [
    {
      "emoji": "sample",
      "count": 1,
      "reacted_by_me": true
    }
  ],
  "comment_count": 1,
  "comments_enabled": true,
  "poll_id": "sample",
  "can_edit": true,
  "can_delete": true,
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(Post.fromJson(json).toJson(), equals(json));
    });
    test('Comment', () {
      final json = <String, dynamic>{
  "id": "sample",
  "post_id": "sample",
  "author": {
    "id": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "is_followed_by_me": true
  },
  "body": "sample",
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(Comment.fromJson(json).toJson(), equals(json));
    });
    test('AppNotification', () {
      final json = <String, dynamic>{
  "id": "sample",
  "target_type": "group_invite",
  "target_id": "sample",
  "actor": {
    "id": "sample",
    "display_name": "sample",
    "username": "sample",
    "photo": {
      "url": "https://example.com/a.jpg",
      "mime_type": "image/jpeg",
      "name": "a.jpg",
      "size_bytes": 1,
      "width": 1,
      "height": 1
    },
    "bio": "sample",
    "interests": [
      "sample"
    ],
    "follower_count": 1,
    "following_count": 1,
    "is_followed_by_me": true
  },
  "text": "sample",
  "is_read": true,
  "created_at": "2026-01-01T00:00:00.000Z"
};
      expect(AppNotification.fromJson(json).toJson(), equals(json));
    });
    test('NotificationSettings', () {
      final json = <String, dynamic>{
  "group_enabled": true,
  "space_enabled": true,
  "poll_enabled": true,
  "event_enabled": true,
  "wallet_enabled": true
};
      expect(NotificationSettings.fromJson(json).toJson(), equals(json));
    });
    test('PrivacySettings', () {
      final json = <String, dynamic>{
  "who_can_find_me": "everyone",
  "who_can_invite_me": "everyone"
};
      expect(PrivacySettings.fromJson(json).toJson(), equals(json));
    });
    test('Report', () {
      final json = <String, dynamic>{
  "target_type": "user",
  "target_id": "sample",
  "reason": "spam",
  "details": "sample"
};
      expect(Report.fromJson(json).toJson(), equals(json));
    });
    test('PollOptionDraft', () {
      final json = <String, dynamic>{
  "text": "sample",
  "image": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  }
};
      expect(PollOptionDraft.fromJson(json).toJson(), equals(json));
    });
    test('PollDraft', () {
      final json = <String, dynamic>{
  "target_type": "group",
  "target_id": "sample",
  "question": "sample",
  "description": "sample",
  "main_image": {
    "url": "https://example.com/a.jpg",
    "mime_type": "image/jpeg",
    "name": "a.jpg",
    "size_bytes": 1,
    "width": 1,
    "height": 1
  },
  "options": [
    {
      "text": "sample",
      "image": {
        "url": "https://example.com/a.jpg",
        "mime_type": "image/jpeg",
        "name": "a.jpg",
        "size_bytes": 1,
        "width": 1,
        "height": 1
      }
    }
  ],
  "allows_multiple": true,
  "closes_at": "2026-01-01T00:00:00.000Z",
  "vote_type": "free",
  "price_per_vote": 1000,
  "votes_per_user": 1
};
      expect(PollDraft.fromJson(json).toJson(), equals(json));
    });
  });

  test('Paged round trips', () {
    final json = <String, dynamic>{
      'items': <dynamic>[
        <String, dynamic>{'emoji': 'x', 'count': 1, 'reacted_by_me': true},
      ],
      'has_more': true,
      'next_cursor': 'abc',
    };
    final page = Paged<Reaction>.fromJson(json, Reaction.fromJson);
    expect(page.toJson((r) => r.toJson()), equals(json));
  });
}
