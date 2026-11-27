# Colabo data models (v1)

Generated for Section A2. These are the data contract between the frontend and the backend team. Everything here is **proposed** until the backend confirms it.

## Conventions

- JSON keys are `snake_case`. Dart fields are `camelCase`.
- IDs are strings. Dates are ISO 8601 UTC strings.
- Money is an integer number of kobo (`Money`). Amounts, fees, totals, balances, earnings, vote counts and percentages are returned by the server. The client never calculates them.
- Enums are `snake_case` strings. An unknown value throws a `FormatException` so contract mismatches show up early.
- A field with `?` may be null. Lists are never null; a missing list parses as empty.
- `copyWith` cannot set a nullable field back to null (standard limitation).
- Public models (`PublicProfile`) never include a phone number. Only `User` (the signed-in account) does.
- `Message` has `group_id` and `sender_id` only. There is no recipient or conversation.
- Lists use `Paged<T>`: `items`, `has_more`, `next_cursor`.
- Shared: `Money` and `MediaFile` live in `lib/core/models`. `MediaFile.localPath` is never sent in JSON; a picked image is not uploaded until the server returns a `url`.

## Models

### PublicProfile

Public view of a person. Never contains a phone number or private details.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| displayName | `display_name` | `String` |  |
| username | `username` | `String` |  |
| photo | `photo` | `MediaFile?` |  |
| bio | `bio` | `String?` |  |
| interests | `interests` | `List<String>` |  |
| followerCount | `follower_count` | `int` |  |
| followingCount | `following_count` | `int` |  |
| isFollowedByMe | `is_followed_by_me` | `bool` | Whether the signed-in user follows this person. |

### User

The signed-in account. Only this model carries a phone number.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| phoneNumber | `phone_number` | `String` | Own account only. |
| displayName | `display_name` | `String` |  |
| username | `username` | `String` |  |
| photo | `photo` | `MediaFile?` |  |
| bio | `bio` | `String?` |  |
| interests | `interests` | `List<String>` |  |
| followerCount | `follower_count` | `int` |  |
| followingCount | `following_count` | `int` |  |
| createdAt | `created_at` | `DateTime` |  |

### AuthSession

Result of a verified OTP. The token goes to token_storage.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| accessToken | `access_token` | `String` |  |
| refreshToken | `refresh_token` | `String?` |  |
| user | `user` | `User` |  |
| isNewUser | `is_new_user` | `bool` | Routes to Username (new) or Home (existing). |

### GroupStreak

Streak state for one group. Counting rules live on the server.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| enabled | `enabled` | `bool` |  |
| currentCount | `current_count` | `int` |  |
| timezone | `timezone` | `String` | Group timezone, IANA name. |
| recentActiveDays | `recent_active_days` | `List<DateTime>` |  |

### GroupPermissions

Who may do what inside a group. Proposed shape.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| whoCanInvite | `who_can_invite` | `GroupPermissionLevel` |  |
| whoCanPost | `who_can_post` | `GroupPermissionLevel` |  |
| whoCanCreatePolls | `who_can_create_polls` | `GroupPermissionLevel` |  |
| whoCanCreateEvents | `who_can_create_events` | `GroupPermissionLevel` |  |

### GroupInvite

An invitation to join a group. The invitee accepts on Group profile.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| groupId | `group_id` | `String` |  |
| groupName | `group_name` | `String` |  |
| groupImage | `group_image` | `MediaFile?` |  |
| invitee | `invitee` | `PublicProfile` |  |
| invitedBy | `invited_by` | `PublicProfile` |  |
| status | `status` | `InvitationStatus` |  |
| createdAt | `created_at` | `DateTime` |  |

### Group

A group as shown in lists, Discover and Group profile.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| name | `name` | `String` |  |
| description | `description` | `String?` |  |
| image | `image` | `MediaFile?` |  |
| cover | `cover` | `MediaFile?` |  |
| privacy | `privacy` | `GroupPrivacy` |  |
| memberCount | `member_count` | `int` |  |
| myRole | `my_role` | `GroupRole?` | Null when the user is not a member. |
| pendingInvite | `pending_invite` | `GroupInvite?` | Set when the user has been invited. |
| streak | `streak` | `GroupStreak` |  |
| permissions | `permissions` | `GroupPermissions` |  |
| notificationsMuted | `notifications_muted` | `bool` | This group only. |
| createdAt | `created_at` | `DateTime` |  |

### GroupMember

A member row on the Members screen.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| profile | `profile` | `PublicProfile` |  |
| role | `role` | `GroupRole` |  |
| joinedAt | `joined_at` | `DateTime` |  |

### Attachment

A file attached to a message.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| type | `type` | `AttachmentType` |  |
| file | `file` | `MediaFile` |  |
| thumbnail | `thumbnail` | `MediaFile?` |  |

### Reaction

Reactions of one emoji on a message or post.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| emoji | `emoji` | `String` |  |
| count | `count` | `int` |  |
| reactedByMe | `reacted_by_me` | `bool` |  |

### Message

A group chat message. groupId and senderId only; there is no recipient.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| groupId | `group_id` | `String` |  |
| senderId | `sender_id` | `String` |  |
| sender | `sender` | `PublicProfile` |  |
| type | `type` | `MessageType` |  |
| body | `body` | `String?` |  |
| createdAt | `created_at` | `DateTime` |  |
| replyToMessageId | `reply_to_message_id` | `String?` |  |
| reactions | `reactions` | `List<Reaction>` |  |
| attachments | `attachments` | `List<Attachment>` |  |
| mentionedUserIds | `mentioned_user_ids` | `List<String>` |  |
| pollId | `poll_id` | `String?` | Set when type is poll. |
| eventId | `event_id` | `String?` | Set when type is event. |

### PollOption

One answer option. Counts and percentages come from the server.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| text | `text` | `String` |  |
| image | `image` | `MediaFile?` |  |
| voteCount | `vote_count` | `int` |  |
| votePercentage | `vote_percentage` | `double` |  |

### Poll

A poll in a group or space. All counts and money come from the server.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| targetType | `target_type` | `PollTargetType` |  |
| targetId | `target_id` | `String` |  |
| creatorId | `creator_id` | `String` |  |
| question | `question` | `String` |  |
| description | `description` | `String?` |  |
| mainImage | `main_image` | `MediaFile?` |  |
| options | `options` | `List<PollOption>` |  |
| allowsMultiple | `allows_multiple` | `bool` |  |
| closesAt | `closes_at` | `DateTime` |  |
| voteType | `vote_type` | `VoteType` |  |
| pricePerVote | `price_per_vote` | `Money?` | Paid polls only. |
| feePerVote | `fee_per_vote` | `Money?` | Server-provided. |
| totalPerVote | `total_per_vote` | `Money?` | Server-provided. |
| votesPerUser | `votes_per_user` | `int` |  |
| totalVotes | `total_votes` | `int` |  |
| status | `status` | `PollStatus` |  |
| myVotedOptionIds | `my_voted_option_ids` | `List<String>` |  |
| myVoteCount | `my_vote_count` | `int` |  |
| canEdit | `can_edit` | `bool` |  |
| createdAt | `created_at` | `DateTime` |  |

### PollPublishPreview

Server summary shown before a paid poll is published.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| pricePerVote | `price_per_vote` | `Money` |  |
| feePerVote | `fee_per_vote` | `Money` |  |
| estimatedProceedsPerVote | `estimated_proceeds_per_vote` | `Money?` | Only when the server can calculate it. |

### VoteQuote

Server quote shown on Paid vote confirmation, before payment.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| pollId | `poll_id` | `String` |  |
| optionIds | `option_ids` | `List<String>` |  |
| price | `price` | `Money` |  |
| fee | `fee` | `Money` |  |
| total | `total` | `Money` |  |
| expiresAt | `expires_at` | `DateTime?` |  |

### VoteReceipt

Receipt after the server confirms a paid vote.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| pollId | `poll_id` | `String` |  |
| optionIds | `option_ids` | `List<String>` |  |
| price | `price` | `Money` |  |
| fee | `fee` | `Money` |  |
| total | `total` | `Money` |  |
| status | `status` | `PaymentStatus` |  |
| reference | `reference` | `String` |  |
| createdAt | `created_at` | `DateTime` |  |
| transactionId | `transaction_id` | `String?` |  |

### Event

A group event. The countdown is derived from startsAt in the UI.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| groupId | `group_id` | `String` |  |
| groupName | `group_name` | `String` |  |
| title | `title` | `String` |  |
| description | `description` | `String?` |  |
| cover | `cover` | `MediaFile?` |  |
| startsAt | `starts_at` | `DateTime` |  |
| endsAt | `ends_at` | `DateTime?` |  |
| locationText | `location_text` | `String?` |  |
| meetingLink | `meeting_link` | `String?` |  |
| attendanceLimit | `attendance_limit` | `int?` |  |
| goingCount | `going_count` | `int` |  |
| maybeCount | `maybe_count` | `int` |  |
| notGoingCount | `not_going_count` | `int` |  |
| myRsvp | `my_rsvp` | `RsvpStatus?` |  |
| creatorId | `creator_id` | `String` |  |
| canEdit | `can_edit` | `bool` |  |

### Bank

A bank in the withdraw bank list.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| code | `code` | `String` |  |
| name | `name` | `String` |  |

### BankAccount

A resolved bank account. accountName comes from name enquiry.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| bankCode | `bank_code` | `String` |  |
| bankName | `bank_name` | `String` |  |
| accountNumber | `account_number` | `String` |  |
| accountName | `account_name` | `String?` |  |

### WalletBalance

Balance as reported by the server. Never edited locally.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| available | `available` | `Money` |  |
| updatedAt | `updated_at` | `DateTime` |  |

### FundingStatus

Funding session and its status. Status is from the server only.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| reference | `reference` | `String` |  |
| status | `status` | `PaymentStatus` |  |
| amount | `amount` | `Money` |  |
| checkoutUrl | `checkout_url` | `String?` | Returned when funding is initiated. |
| updatedAt | `updated_at` | `DateTime?` |  |

### Transaction

A wallet transaction.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| type | `type` | `TransactionType` |  |
| amount | `amount` | `Money` |  |
| status | `status` | `TransactionStatus` |  |
| reference | `reference` | `String` |  |
| createdAt | `created_at` | `DateTime` |  |
| bankAccount | `bank_account` | `BankAccount?` | Withdrawals only. |
| pollId | `poll_id` | `String?` | Vote payment, poll earnings and refund. |
| description | `description` | `String?` |  |

### Space

A public or controlled channel-like community.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| name | `name` | `String` |  |
| description | `description` | `String?` |  |
| category | `category` | `String` |  |
| visibility | `visibility` | `SpaceVisibility` |  |
| image | `image` | `MediaFile?` |  |
| cover | `cover` | `MediaFile?` |  |
| followerCount | `follower_count` | `int` |  |
| isFollowedByMe | `is_followed_by_me` | `bool` |  |
| myRole | `my_role` | `SpaceRole?` | Null when the user only views. |
| commentsEnabled | `comments_enabled` | `bool` |  |
| admins | `admins` | `List<PublicProfile>` | Filled for Space settings. |
| createdAt | `created_at` | `DateTime` |  |

### Post

A space post.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| spaceId | `space_id` | `String` |  |
| author | `author` | `PublicProfile` |  |
| body | `body` | `String?` |  |
| images | `images` | `List<MediaFile>` |  |
| reactions | `reactions` | `List<Reaction>` |  |
| commentCount | `comment_count` | `int` |  |
| commentsEnabled | `comments_enabled` | `bool` |  |
| pollId | `poll_id` | `String?` |  |
| canEdit | `can_edit` | `bool` |  |
| canDelete | `can_delete` | `bool` |  |
| createdAt | `created_at` | `DateTime` |  |

### Comment

A comment on a post.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| postId | `post_id` | `String` |  |
| author | `author` | `PublicProfile` |  |
| body | `body` | `String` |  |
| createdAt | `created_at` | `DateTime` |  |

### AppNotification

A notification item. Named to avoid clashing with Flutter Notification.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| id | `id` | `String` |  |
| targetType | `target_type` | `NotificationTargetType` |  |
| targetId | `target_id` | `String` |  |
| actor | `actor` | `PublicProfile?` |  |
| text | `text` | `String` |  |
| isRead | `is_read` | `bool` |  |
| createdAt | `created_at` | `DateTime` |  |

### NotificationSettings

Account-wide notification preferences. Per-group settings live on Group.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| groupEnabled | `group_enabled` | `bool` |  |
| spaceEnabled | `space_enabled` | `bool` |  |
| pollEnabled | `poll_enabled` | `bool` |  |
| eventEnabled | `event_enabled` | `bool` |  |
| walletEnabled | `wallet_enabled` | `bool` |  |

### PrivacySettings

Who can find and invite the user.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| whoCanFindMe | `who_can_find_me` | `ProfileDiscoverability` |  |
| whoCanInviteMe | `who_can_invite_me` | `InvitePermission` |  |

### Report

A report sent for a user, group, space, post, poll or message.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| targetType | `target_type` | `ReportTargetType` |  |
| targetId | `target_id` | `String` |  |
| reason | `reason` | `ReportReason` |  |
| details | `details` | `String?` |  |

### PollOptionDraft

One option the creator enters when creating or editing a poll.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| text | `text` | `String` |  |
| image | `image` | `MediaFile?` | Already uploaded through MediaRepository. |

### PollDraft

What the creator submits for a poll. Price is entered by the creator; the server returns the fee.

| Field | JSON key | Type | Notes |
| --- | --- | --- | --- |
| targetType | `target_type` | `PollTargetType` |  |
| targetId | `target_id` | `String` |  |
| question | `question` | `String` |  |
| description | `description` | `String?` |  |
| mainImage | `main_image` | `MediaFile?` |  |
| options | `options` | `List<PollOptionDraft>` |  |
| allowsMultiple | `allows_multiple` | `bool` |  |
| closesAt | `closes_at` | `DateTime` |  |
| voteType | `vote_type` | `VoteType` |  |
| pricePerVote | `price_per_vote` | `Money?` | Paid polls only. |
| votesPerUser | `votes_per_user` | `int` |  |

## Enums

- **TransactionType**: `fund`, `withdraw`, `vote_payment`, `poll_earnings`, `refund`
- **TransactionStatus**: `pending`, `successful`, `failed`, `reversed`
- **PaymentStatus**: `pending`, `successful`, `failed`
- **PollStatus**: `open`, `closed`, `cancelled`
- **VoteType**: `free`, `paid`
- **PollTargetType**: `group`, `space`
- **InvitationStatus**: `pending`, `accepted`, `declined`, `cancelled`
- **RsvpStatus**: `going`, `maybe`, `not_going`
- **GroupRole**: `owner`, `admin`, `member`
- **SpaceRole**: `owner`, `admin`, `follower`
- **GroupPrivacy**: `public`, `private`
- **SpaceVisibility**: `public`, `controlled`
- **GroupPermissionLevel**: `admins`, `all_members`
- **ReportTargetType**: `user`, `group`, `space`, `post`, `poll`, `message`
- **ReportReason**: `spam`, `harassment`, `hate_or_abuse`, `inappropriate`, `scam`, `other`
- **NotificationTargetType**: `group_invite`, `group_chat`, `poll`, `event`, `post`, `person`, `transaction`
- **MessageType**: `text`, `attachment`, `poll`, `event`, `system`
- **AttachmentType**: `image`, `video`, `file`
- **ProfileDiscoverability**: `everyone`, `followers_only`, `nobody`
- **InvitePermission**: `everyone`, `followers_only`, `nobody`

## Not modelled (decided)

- No `Connection` model: v1 uses Follow and Add to Group only.
- No separate `Rsvp` model: the user's RSVP is the `RsvpStatus` enum on `Event`, with counts on `Event`.
- Request bodies for create and edit calls (create poll, create event, create post and so on) are defined as method parameters in the repository interfaces in task A3, not as models.
