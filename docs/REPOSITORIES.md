# Repository interfaces (v1)

Generated for Section A3. These are the contract between the app and the backend. Every ViewModel talks only to these interfaces. Each one gets a mock implementation (JSON assets) and a remote implementation (ApiClient). The backend team implements the remote ones. Everything is **proposed** until confirmed.

## Rules

- Methods return models from `docs/MODELS.md`. Lists use `Paged<T>` with a `cursor`.
- Failures throw `ApiException` (added in section B). ViewModels turn that into the error state.
- Pictures and files are uploaded first with `MediaRepository.upload`. Create and edit methods receive the uploaded `MediaFile` (with a url), never a local path.
- Money, fees, totals, balances and vote counts are returned by the server. The client does not calculate them.
- There is no connection, one-on-one chat, Secret Room or group finance interface in v1.

## AuthRepository

Sign up, login, session and account. Implementations save and clear the token through token_storage.

| Method | What it does |
| --- | --- |
| `Future<void> requestOtp({required String phoneNumber, required bool isSignUp})` | Sends an OTP. Sign up and login both start here. |
| `Future<void> resendOtp({required String phoneNumber})` | Sends the OTP again. |
| `Future<AuthSession> verifyOtp({required String phoneNumber, required String code})` | Verifies the code. The remote implementation stores the token. |
| `Future<bool> isUsernameAvailable(String username)` | Whether a username is free. |
| `Future<User> setUsername(String username)` | Sets the username during sign-up. |
| `Future<User?> restoreSession()` | Used by Splash. Returns the user when a valid session exists, otherwise null. |
| `Future<void> logout()` | Clears the session. |
| `Future<void> deleteAccount()` | Deletes the account. The session ends on success. |

## UserRepository

Profiles, following, blocking and privacy.

| Method | What it does |
| --- | --- |
| `Future<User> getMe()` | The signed-in user. |
| `Future<User> updateMyProfile({String? displayName, String? username, String? bio, List<String>? interests, MediaFile? photo})` | Edits the own profile. Photo must already be uploaded. |
| `Future<PublicProfile> getProfile(String userId)` | A public profile. Never includes a phone number. |
| `Future<Paged<PublicProfile>> discoverPeople({String? query, String? cursor})` | Meet People and people search. Results follow privacy settings. |
| `Future<Paged<PublicProfile>> getFollowers(String userId, {String? cursor})` | Accounts that follow this user. |
| `Future<Paged<PublicProfile>> getFollowing(String userId, {String? cursor})` | Accounts this user follows. |
| `Future<void> followUser(String userId)` | Follows a user. |
| `Future<void> unfollowUser(String userId)` | Unfollows a user. |
| `Future<void> blockUser(String userId)` | Blocks a user. |
| `Future<void> unblockUser(String userId)` | Unblocks a user. |
| `Future<Paged<PublicProfile>> getBlockedUsers({String? cursor})` | Blocked accounts list. |
| `Future<PrivacySettings> getPrivacySettings()` | Who can find me and invite me. |
| `Future<PrivacySettings> updatePrivacySettings(PrivacySettings settings)` | Saves privacy settings. |

## MediaRepository

Uploads. A picked file is not uploaded until this returns a MediaFile with a url.

| Method | What it does |
| --- | --- |
| `Future<MediaFile> upload(MediaFile local)` | Uploads a local file and returns the server MediaFile. |

## GroupRepository

Groups, membership, invites, members and streaks. Group chat is in ChatRepository.

| Method | What it does |
| --- | --- |
| `Future<Paged<Group>> getMyGroups({String? cursor})` | Groups the user belongs to. |
| `Future<Paged<Group>> discoverGroups({String? query, String? cursor})` | Public groups to join, and group search. |
| `Future<List<Group>> getSuggestedGroups({int limit = 10})` | Suggested groups for Home. |
| `Future<Group> getGroup(String groupId)` | One group (Group profile). |
| `Future<Group> createGroup({required String name, String? description, MediaFile? image, MediaFile? cover, required GroupPrivacy privacy})` | Creates a group. Images must already be uploaded. |
| `Future<Group> updateGroup(String groupId, {String? name, String? description, MediaFile? image, MediaFile? cover, GroupPrivacy? privacy, GroupPermissions? permissions})` | Edits a group (owner or admin). |
| `Future<Group> joinGroup(String groupId)` | Joins a public group. |
| `Future<void> leaveGroup(String groupId)` | Leaves a group. |
| `Future<void> deleteGroup(String groupId)` | Deletes a group (owner). |
| `Future<Group> acceptInvite(String inviteId)` | Accepts an invite. A private group adds the user only after this. |
| `Future<void> declineInvite(String inviteId)` | Declines an invite. |
| `Future<Paged<GroupMember>> getMembers(String groupId, {String? cursor})` | Members list. |
| `Future<List<GroupInvite>> getPendingInvites(String groupId)` | Pending invites for a private group. |
| `Future<GroupInvite> inviteUser({required String groupId, required String userId})` | Invites a person. Not a connection request. |
| `Future<List<Group>> getInvitableGroups({required String userId})` | Groups the user may invite this person into (Add to Group). |
| `Future<void> removeMember({required String groupId, required String userId})` | Removes a member (owner or admin). |
| `Future<GroupMember> changeMemberRole({required String groupId, required String userId, required GroupRole role})` | Changes a member role (owner or admin). |
| `Future<GroupStreak> getStreak(String groupId)` | Streak state. Counting rules live on the server. |
| `Future<GroupStreak> updateStreakSettings({required String groupId, bool? enabled, String? timezone})` | Turns streaks on or off and sets the timezone. |
| `Future<void> setGroupNotificationsMuted({required String groupId, required bool muted})` | Mutes or unmutes this group only. |

## ChatRepository

Group chat only. There is no one-on-one chat.

| Method | What it does |
| --- | --- |
| `Future<Paged<Message>> getMessages(String groupId, {String? cursor})` | Older messages, newest first, by cursor. |
| `Stream<Message> watchMessages(String groupId)` | Live messages for a group. The mock emits fake ones; the backend supplies a real stream. |
| `Future<Message> sendMessage({required String groupId, String? body, List<MediaFile> attachments = const [], String? replyToMessageId, List<String> mentionedUserIds = const []})` | Sends a message. Attachments must already be uploaded; the server decides the attachment type. |
| `Future<Message> addReaction({required String groupId, required String messageId, required String emoji})` | Adds a reaction. |
| `Future<Message> removeReaction({required String groupId, required String messageId, required String emoji})` | Removes a reaction. |

## SpaceRepository

Spaces, posts and comments. Owners and admins publish.

| Method | What it does |
| --- | --- |
| `Future<Paged<Space>> getFollowedSpaces({String? cursor})` | Spaces the user follows. |
| `Future<Paged<Space>> discoverSpaces({String? query, String? cursor})` | Spaces to discover, and space search. |
| `Future<List<Space>> getSuggestedSpaces({int limit = 10})` | Suggested spaces for Home. |
| `Future<Space> getSpace(String spaceId)` | One space. |
| `Future<Space> createSpace({required String name, String? description, required String category, required SpaceVisibility visibility, MediaFile? image, MediaFile? cover})` | Creates a space. Images must already be uploaded. |
| `Future<Space> updateSpace(String spaceId, {String? name, String? description, String? category, SpaceVisibility? visibility, MediaFile? image, MediaFile? cover, bool? commentsEnabled})` | Edits a space (owner or admin). |
| `Future<void> followSpace(String spaceId)` | Follows a space. |
| `Future<void> unfollowSpace(String spaceId)` | Unfollows a space. |
| `Future<Paged<Post>> getPosts(String spaceId, {String? cursor})` | Posts in a space. |
| `Future<Post> getPost(String postId)` | One post. |
| `Future<Post> createPost({required String spaceId, String? body, List<MediaFile> images = const [], String? pollId})` | Creates a post (owner or admin). |
| `Future<Post> updatePost(String postId, {String? body, List<MediaFile>? images, String? pollId})` | Edits a post (author). |
| `Future<void> deletePost(String postId)` | Deletes a post. |
| `Future<Post> addPostReaction({required String postId, required String emoji})` | Reacts to a post. |
| `Future<Post> removePostReaction({required String postId, required String emoji})` | Removes a reaction from a post. |
| `Future<Paged<Comment>> getComments(String postId, {String? cursor})` | Comments on a post, when the space allows them. |
| `Future<Comment> addComment({required String postId, required String body})` | Adds a comment. |

## PollRepository

Polls for groups and spaces. Fees, totals and counts always come from the server.

| Method | What it does |
| --- | --- |
| `Future<Poll> getPoll(String pollId)` | One poll. |
| `Future<Paged<Poll>> getPolls({required PollTargetType targetType, required String targetId, String? cursor})` | Polls for a group or space. |
| `Future<PollPublishPreview> getPublishPreview({required Money pricePerVote})` | Server summary shown before a paid poll is published. |
| `Future<Poll> createPoll(PollDraft draft)` | Creates a poll. Images must already be uploaded. |
| `Future<Poll> updatePoll(String pollId, PollDraft draft)` | Edits a poll (author). |
| `Future<Poll> voteFree({required String pollId, required List<String> optionIds})` | Votes on a free poll. |
| `Future<VoteQuote> getVoteQuote({required String pollId, required List<String> optionIds})` | Server quote (price, fee, total) shown before paying. |
| `Future<VoteReceipt> confirmPaidVote({required String pollId, required List<String> optionIds})` | Pays and votes from the wallet. Succeeds only when the server confirms payment. |

## EventRepository

Group events and RSVPs.

| Method | What it does |
| --- | --- |
| `Future<Event> getEvent(String eventId)` | One event. |
| `Future<Paged<Event>> getGroupEvents(String groupId, {String? cursor})` | Events of a group. |
| `Future<List<Event>> getUpcomingEvents({int limit = 10})` | Upcoming events for the user groups (Home). |
| `Future<Event> createEvent({required String groupId, required String title, String? description, required DateTime startsAt, DateTime? endsAt, String? locationText, String? meetingLink, int? attendanceLimit, MediaFile? cover})` | Creates an event. Cover must already be uploaded. |
| `Future<Event> updateEvent(String eventId, {String? title, String? description, DateTime? startsAt, DateTime? endsAt, String? locationText, String? meetingLink, int? attendanceLimit, MediaFile? cover})` | Edits an event (creator). |
| `Future<Event> setRsvp({required String eventId, required RsvpStatus status})` | Sets the user RSVP. |

## WalletRepository

Balance, fund, withdraw and history only. The client never changes the balance; it refetches.

| Method | What it does |
| --- | --- |
| `Future<WalletBalance> getBalance()` | Balance from the server. |
| `Future<Paged<Transaction>> getTransactions({String? cursor})` | Transaction history. |
| `Future<Transaction> getTransaction(String transactionId)` | One transaction. |
| `Future<FundingStatus> initiateFunding({required Money amount})` | Starts funding. Returns a reference and a checkout url. |
| `Future<FundingStatus> getFundingStatus(String reference)` | Funding status after checkout. Pending, successful or failed come from the server only. |
| `Future<List<Bank>> getBanks()` | Banks for withdrawal. |
| `Future<BankAccount> resolveAccount({required String bankCode, required String accountNumber})` | Name enquiry for a bank account. |
| `Future<Transaction> withdraw({required Money amount, required BankAccount account})` | Requests a withdrawal. Stays pending until the server confirms. |

## NotificationRepository

Notification list and account-wide settings. Group-specific mute is on GroupRepository.

| Method | What it does |
| --- | --- |
| `Future<Paged<AppNotification>> getNotifications({String? cursor})` | Notifications, newest first. |
| `Future<int> getUnreadCount()` | Unread count for the Home badge. |
| `Future<void> markRead(String notificationId)` | Marks one notification read. |
| `Future<void> markAllRead()` | Marks all read. |
| `Future<NotificationSettings> getSettings()` | Account-wide settings. |
| `Future<NotificationSettings> updateSettings(NotificationSettings settings)` | Saves account-wide settings. |
| `Future<void> registerDeviceToken({required String token, required String platform})` | Registers the device for push notifications. |

## ReportRepository

Reports for users, groups, spaces, posts, polls and messages.

| Method | What it does |
| --- | --- |
| `Future<void> submitReport(Report report)` | Sends a report. |

