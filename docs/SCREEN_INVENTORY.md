# Colabo screen inventory (v1)

Every product screen in v1, grouped in the build order from `.cursor/rules/04-current-phase.mdc`. Section A produces this document only. No screens are built here.

Finished navigation is what this file describes. Section C may show a temporary "coming soon" state on the five tabs until the owning feature replaces it.

## How to read a screen

- **Opened with:** route ids. Screens receive ids, not whole objects.
- **Data:** what the screen must show. Shapes are defined later by models and `docs/API_CONTRACT.md`.
- **Navigates to:** other screens a control on this screen opens.
- Every screen renders loading, error, empty, and data. Lists paginate and pull to refresh.
- The shell’s five tabs are Home, Spaces, Groups, Wallet, and Profile. Tab roots are listed under the feature that owns them.

## Scope

v1 includes group chat, Spaces, Meet People (Follow and Add to Group), polls, events, streaks, wallet (balance, fund, withdraw, history), notifications, profile, and settings.

Held for section O, and omitted below: Secret Rooms, group finance (Ajo, contributions, savings, donations), and voice rooms.

Also omitted: connection requests, one-on-one chats, an inbox, a Message action, stories, status, personal posts, wallet send or receive, voice notes, and chat message search.

Poll earnings go to the creator's personal wallet only. Group wallets come with group finance in section O.

Search covers people, groups, and spaces only. Searching posts and events is out of v1.

## Shared navigation

- No session opens Welcome. A valid session does not open auth screens.
- Splash reads the stored token and opens Home or Welcome.
- Logout clears the session and opens Welcome.
- A 401 clears the session and opens Login.
- Bottom tabs switch between Home, Spaces, Groups, Wallet, and Profile.
- These are sheets or dialogs, not screens: chat create menu, image picker, block confirmation, leave-group confirmation, delete-group confirmation, and delete-post confirmation.

## Index

| #   | Screen                              | Feature                   |
| --- | ----------------------------------- | ------------------------- |
| 1   | Component gallery                   | B. Core (temporary)       |
| 2   | Splash                              | C. Auth                   |
| 3   | Welcome                             | C. Auth                   |
| 4   | Sign up                             | C. Auth                   |
| 5   | Login                               | C. Auth                   |
| 6   | OTP                                 | C. Auth                   |
| 7   | Username                            | C. Auth                   |
| 8   | Profile setup                       | C. Auth                   |
| 9   | Notification permission explanation | C. Auth                   |
| 10  | Create poll                         | D. Polls                  |
| 11  | Poll detail                         | D. Polls                  |
| 12  | Paid vote confirmation              | D. Polls                  |
| 13  | Create event                        | E. Events                 |
| 14  | Event detail                        | E. Events                 |
| 15  | Wallet                              | F. Wallet                 |
| 16  | Fund wallet                         | F. Wallet                 |
| 17  | Funding status                      | F. Wallet                 |
| 18  | Withdraw                            | F. Wallet                 |
| 19  | Transaction history                 | F. Wallet                 |
| 20  | Transaction detail                  | F. Wallet                 |
| 21  | Spaces                              | G. Spaces                 |
| 22  | Space detail                        | G. Spaces                 |
| 23  | Create space                        | G. Spaces                 |
| 24  | Space settings                      | G. Spaces                 |
| 25  | Create post                         | G. Spaces                 |
| 26  | Post detail                         | G. Spaces                 |
| 27  | Groups                              | H. Groups                 |
| 28  | Create group                        | H. Groups                 |
| 29  | Group profile                       | H. Groups                 |
| 30  | Group settings                      | H. Groups                 |
| 31  | Members                             | H. Groups                 |
| 32  | Invite member                       | H. Groups                 |
| 33  | Group streak                        | H. Groups                 |
| 34  | Group chat                          | I. Group chat             |
| 35  | Attachment viewer                   | I. Group chat             |
| 36  | Meet People                         | J. Meet People            |
| 37  | Person profile                      | J. Meet People            |
| 38  | Followers list                      | J. Meet People            |
| 39  | Following list                      | J. Meet People            |
| 40  | Add to Group                        | J. Meet People            |
| 41  | Notifications                       | K. Notifications          |
| 42  | Profile                             | L. Profile and Settings   |
| 43  | Edit profile                        | L. Profile and Settings   |
| 44  | Settings                            | L. Profile and Settings   |
| 45  | Notification settings               | L. Profile and Settings   |
| 46  | Privacy settings                    | L. Profile and Settings   |
| 47  | Privacy policy                      | L. Profile and Settings   |
| 48  | Terms of service                    | L. Profile and Settings   |
| 49  | About and help                      | L. Profile and Settings   |
| 50  | Blocked accounts                    | L. Profile and Settings   |
| 51  | Delete account                      | L. Profile and Settings   |
| 52  | Report                              | L. Profile and Settings   |
| 53  | Home                                | M. Home and global search |
| 54  | Search                              | M. Home and global search |

## B. Core (temporary)

### 1. Component gallery

Temporary developer screen for the shared components in section B. It is not linked from product navigation and is removed before release.

- **Opened with:** nothing.
- **Data:** sample props for each shared component. No repository data.
- **Navigates to:** nowhere.

## C. Router, shell, and auth

The shell hosts the five tabs. Their real screens are Home, Spaces, Groups, Wallet, and Profile, documented in the features below. Auth screens sit outside the shell.

Sign up runs Welcome → Sign up → OTP → Username → Profile setup → Notification permission explanation → Home. Login runs Welcome → Login → OTP → Home.

### 2. Splash

Reads the stored session and routes on.

- **Opened with:** nothing.
- **Data:** whether a token is stored.
- **Navigates to:** Home when a session exists. Welcome when it does not.

### 3. Welcome

Logged-out start.

- **Opened with:** nothing.
- **Data:** none.
- **Navigates to:** Sign up, Login.

### 4. Sign up

Collects a phone number for a new account.

- **Opened with:** nothing.
- **Data:** phone number entered on the form.
- **Navigates to:** OTP, carrying the phone number and the sign-up flow. Welcome via back.

### 5. Login

Collects a phone number for an existing account.

- **Opened with:** nothing. Also opened after a 401.
- **Data:** phone number entered on the form.
- **Navigates to:** OTP, carrying the phone number and the login flow. Welcome via back.

### 6. OTP

Verifies the code. The mock accepts any code and stores a fake token.

- **Opened with:** phone number, and whether this is sign up or login.
- **Data:** the code entered, and resend availability.
- **Navigates to:** Username after a new sign-up. Home after login. Stays here on an invalid code or resend.

### 7. Username

Chooses the public username after sign-up.

- **Opened with:** nothing beyond the new session.
- **Data:** username entered, and whether it is available.
- **Navigates to:** Profile setup when the name is available.

### 8. Profile setup

Finishes a new account: display name, photo, short bio, and interests. The photo is previewed on this screen before submit. Cancelling the picker stays here.

- **Opened with:** nothing beyond the new session.
- **Data:** display name, chosen photo, bio, interests.
- **Navigates to:** Notification permission explanation on success.

### 9. Notification permission explanation

Onboarding step before Home. Explains why the app asks for notifications, then requests the system permission. Allow and skip both continue.

- **Opened with:** nothing beyond the new session.
- **Data:** the explanation copy, and whether the system permission is already granted.
- **Navigates to:** Home.

## D. Polls

Poll screens are shared by Groups and Spaces. Each one is opened with a target id: a group id or a space id. The client displays price, fee, and total from the server. It does not calculate fees, totals, or earnings.

Create poll also opens as edit for the author, with the poll id. Publishing ends on a confirmation step on this screen.

### 10. Create poll

- **Opened with:** target type (group or space) and target id. Poll id when editing.
- **Data:** question, optional description, options, main image, option images, multiple choice on or off, closing date and time, free or paid, price per vote entered by the creator when paid, and votes per user. The publish confirmation step shows a summary and the fee returned by the server. Edit loads the existing poll.
- **Navigates to:** back to the caller (Group chat, Space detail, or Post detail) after the summary is confirmed.

### 11. Poll detail

- **Opened with:** poll id.
- **Data:** question, description, options, main image, option images, multiple choice, closing date and time, votes per user, vote counts, whether the user has voted, close state, and, when paid, price per vote, fee, and total. All counts and money come from the server.
- **Navigates to:** Paid vote confirmation when the user votes on a paid poll. Report. A free vote stays on this screen and refreshes from the server.

### 12. Paid vote confirmation

Shows the fee summary, then submits the vote only after the server confirms payment. A confirmed vote stays on this screen in a receipt state.

- **Opened with:** poll id and the selected option id.
- **Data:** price, fee, total, and payment status (pending, successful, failed), all from the server. The receipt shows amount, time, and reference.
- **Navigates to:** Poll detail after a confirmed result. Transaction detail from the receipt. Wallet if the user chooses to fund an insufficient balance.

## E. Events

Events belong to a group. Cards and countdowns on other screens open Event detail. Create event also opens as edit for the creator, with the event id.

### 13. Create event

- **Opened with:** group id. Event id when editing.
- **Data:** title, description, date, start and end time, location text, online meeting link, optional attendance limit, cover image preview. Edit loads the existing event.
- **Navigates to:** Event detail on success, or back to the caller (Group chat or Group profile).

### 14. Event detail

- **Opened with:** event id.
- **Data:** title, description, cover, date, start and end, location, online meeting link, attendance limit and count, countdown, the user’s RSVP, RSVP counts, host group id, and whether the user can edit.
- **Navigates to:** Create event when the creator edits. Group profile for the host group.

## F. Wallet

Balance, fund, withdraw, and history only. Amounts are integer kobo and formatted with the shared money text. The screen never changes the balance itself; it refetches. No card details, provider secrets, send, or receive. The mock shows a test-mode label.

Transaction types are fund, withdraw, vote payment, poll earnings, and refund.

Checkout itself is the payment provider’s screen, outside the app. Funding status is where the app returns.

### 15. Wallet

Tab root.

- **Opened with:** nothing. Uses the signed-in user.
- **Data:** balance, and a short list of recent transactions.
- **Navigates to:** Fund wallet, Withdraw, Transaction history, Transaction detail.

### 16. Fund wallet

- **Opened with:** nothing. Optional amount when arriving from Paid vote confirmation.
- **Data:** amount entered. The balance is not edited here.
- **Navigates to:** the provider checkout after funding is initiated, then Funding status with the server reference.

### 17. Funding status

- **Opened with:** funding reference.
- **Data:** status from the server only: pending, successful, or failed. Updated balance after success, refetched.
- **Navigates to:** Wallet.

### 18. Withdraw

- **Opened with:** nothing.
- **Data:** bank list, account number, the account name returned by name enquiry, amount, and status (pending until the server confirms, then successful or failed). Balance is refetched after a confirmed result.
- **Navigates to:** Wallet after a confirmed result. Stays here while resolving the account name or showing an error.

### 19. Transaction history

- **Opened with:** nothing.
- **Data:** paginated transactions. Each has a type (fund, withdraw, vote payment, poll earnings, or refund), amount, status, time, and reference.
- **Navigates to:** Transaction detail.

### 20. Transaction detail

- **Opened with:** transaction id.
- **Data:** type (fund, withdraw, vote payment, poll earnings, or refund), amount, status, time, reference, the bank account on a withdrawal, and the poll id on a vote payment, poll earnings, or refund.
- **Navigates to:** Poll detail when the transaction is tied to a poll.

## G. Spaces

Owners and admins publish posts and polls. Followers follow, react, comment when the space allows it, and vote. Comments are part of Post detail, not a separate screen.

### 21. Spaces

Tab root. Two lists on one screen: spaces the user follows, and spaces to discover.

- **Opened with:** nothing.
- **Data:** for each space, id, name, cover image, category, and follower count, plus whether the user follows it.
- **Navigates to:** Space detail, Create space.

### 22. Space detail

- **Opened with:** space id.
- **Data:** name, cover image, description, category, visibility, follower count, the user’s role (owner, admin, follower, or none), whether comments are enabled, posts, and polls.
- **Navigates to:** Post detail, Poll detail, Create post and Create poll (owner or admin), Space settings (owner or admin). Follow and unfollow stay on this screen.

### 23. Create space

- **Opened with:** nothing.
- **Data:** name, description, category, visibility, cover image preview.
- **Navigates to:** Space detail for the new space.

### 24. Space settings

- **Opened with:** space id.
- **Data:** name, description, cover image, category, visibility, comments enabled, and the admin list (public profile summary).
- **Navigates to:** Person profile for an admin. Back to Space detail on save.

### 25. Create post

Also opens as edit for the author, with the post id.

- **Opened with:** space id. Post id when editing.
- **Data:** body, image previews, and an optional poll id to attach. Edit loads the existing post.
- **Navigates to:** Create poll for this space, then back here with the new poll id. Post detail on success.

### 26. Post detail

- **Opened with:** post id.
- **Data:** author public profile, body, images, reactions, comments when the space allows them, attached poll id, and whether the user can edit or delete.
- **Navigates to:** Attachment viewer for an image, Poll detail when a poll is attached, Person profile for the author or a commenter, Create post when the author edits, Report. Delete confirms in a dialog and returns to Space detail.

## H. Groups

List, create, profile, settings, members, and streaks. The Groups tab includes the user’s groups and a Discover section of public groups to join. Public groups can be joined from the profile. A private group is joined only when an invited person accepts. There is no request-to-join screen.

Until Group chat exists, a row in My groups opens Group profile. After section I, a My groups row opens Group chat. A Discover row opens Group profile.

### 27. Groups

Tab root. Two lists on one screen: groups the user belongs to, and Discover (public groups to join).

- **Opened with:** nothing.
- **Data:** for each of my groups, id, name, image, privacy, member count, streak summary, and the user’s role. For each Discover group, id, name, image, and member count.
- **Navigates to:** Group chat from a joined row (Group profile until chat is built). Group profile from a Discover row. Create group.

### 28. Create group

- **Opened with:** nothing.
- **Data:** name, description, image preview, and privacy (public or private).
- **Navigates to:** Group profile for the new group.

### 29. Group profile

- **Opened with:** group id.
- **Data:** name, image, description, privacy, member count, the user’s role or pending invite, streak summary when engagement streaks are on, upcoming events, and polls.
- **Navigates to:** Group chat (members), Members, Group settings (owner or admin), Group streak when streaks are on, Event detail, Create event (owner or admin), Poll detail. Join (public) and accept or decline invite (private) stay on this screen.

### 30. Group settings

- **Opened with:** group id.
- **Data:** name, description, image, privacy, the user’s role, engagement (streaks on or off), group timezone, this group’s notification preferences, and member permissions. Account-wide notification preferences live on Notification settings.
- **Navigates to:** Members. Leave and delete confirm in a dialog; after either succeeds, Groups.

### 31. Members

- **Opened with:** group id.
- **Data:** members with public profile summary and role, and pending invites for a private group.
- **Navigates to:** Person profile, Invite member (owner or admin). Remove member and change role stay on this screen for an owner or admin.

### 32. Invite member

Sends an invite. The invited person accepts from Group profile. This is not a connection request. Results follow Privacy settings for who can be invited.

- **Opened with:** group id.
- **Data:** search text, and matching public profiles (no phone numbers).
- **Navigates to:** Person profile. Stays here after an invite is sent.

### 33. Group streak

- **Opened with:** group id.
- **Data:** current streak count and recent activity days when engagement streaks are on. An off state when streaks are disabled for the group.
- **Navigates to:** nowhere beyond back.

## I. Group chat

Messages have a group id and a sender id only. Replies quote another message in the same group. Reactions sit on the message. There is no recipient and no conversation. Voice notes and chat message search are out of v1.

The create menu is a sheet on Group chat. It opens Create poll and Create event with this group id.

### 34. Group chat

- **Opened with:** group id.
- **Data:** paginated messages (sender public profile, body, time, reply-to message id, reactions, attachments, and mentions), live updates from the chat stream, and the user’s role. Attachments are photos, videos, and files. The header shows the group name, image, member count, and the streak indicator, which appears only when engagement streaks are on.
- **Navigates to:** Group profile (header), Group streak (streak indicator), Attachment viewer, Create poll, Create event, Poll detail and Event detail from cards posted in the chat, Person profile from a sender’s avatar, Report for a message.

### 35. Attachment viewer

- **Opened with:** message id and attachment index, or a post image id when opened from Post detail.
- **Data:** the image to show, or the video to play. A file attachment opens with the device instead of this screen.
- **Navigates to:** nowhere beyond back.

## J. Meet People

Reached from Home and from Search. A person card offers Follow, Add to Group, and View Profile. Profiles show public fields only. Phone numbers and other private details are never shown. Discovery follows Privacy settings for who can find the signed-in user, and who the signed-in user is allowed to find.

### 36. Meet People

- **Opened with:** nothing.
- **Data:** paginated public profiles (id, name, username, photo, bio, interests) and whether the user already follows each person.
- **Navigates to:** Person profile, Add to Group.

### 37. Person profile

- **Opened with:** user id.
- **Data:** name, username, photo, bio, interests, follower count, following count, and whether the signed-in user follows them. No phone number and no private details.
- **Navigates to:** Followers list, Following list, Add to Group, Report. Follow, unfollow, and block stay here (block confirms in a dialog).

### 38. Followers list

- **Opened with:** user id.
- **Data:** paginated public profiles of accounts that follow this user.
- **Navigates to:** Person profile.

### 39. Following list

- **Opened with:** user id.
- **Data:** paginated public profiles of accounts this user follows.
- **Navigates to:** Person profile.

### 40. Add to Group

Pick a group to invite this person into. They accept on Group profile before a private group adds them. The action is available only when Privacy settings allow this invite.

- **Opened with:** user id.
- **Data:** groups where the signed-in user can invite, with name, image, and privacy.
- **Navigates to:** Group profile of the chosen group after the invite is sent.

## K. Notifications

### 41. Notifications

- **Opened with:** nothing.
- **Data:** paginated items with actor public profile, text, time, read state, target type, and target id.
- **Navigates to:** the target screen for that item: Group profile (invite), Group chat, Poll detail, Event detail, Post detail, Person profile, or Transaction detail.

## L. Profile and Settings

Profile is the signed-in user’s own profile. Report, block, privacy policy, terms, and account deletion live here so the app can meet store rules before release. Blocking is a confirmation dialog; the list of blocked accounts is a screen.

### 42. Profile

Tab root.

- **Opened with:** nothing. Uses the signed-in user.
- **Data:** name, username, photo, bio, interests, follower count, following count, and the user’s groups and followed spaces in short form.
- **Navigates to:** Edit profile, Settings, Followers list, Following list, Group profile, Space detail. This screen is the signed-in user’s own profile.

### 43. Edit profile

- **Opened with:** nothing. Uses the signed-in user.
- **Data:** display name, username (availability when changed), photo preview, bio, interests.
- **Navigates to:** Profile on save.

### 44. Settings

- **Opened with:** nothing.
- **Data:** theme choice (dark default, light optional), and entries to the screens below. Logout is an action on this screen.
- **Navigates to:** Edit profile, Notification settings, Privacy settings, Blocked accounts, Privacy policy, Terms of service, About and help, Delete account. Logout opens Welcome.

### 45. Notification settings

Account-wide notification preferences. Preferences for a single group stay on Group settings.

- **Opened with:** nothing.
- **Data:** system permission status, and toggles for group, space, poll, event, and wallet notifications.
- **Navigates to:** nowhere beyond back.

### 46. Privacy settings

- **Opened with:** nothing.
- **Data:** who can find me, and who can invite me to groups.
- **Navigates to:** nowhere beyond back. Meet People, Search, and Invite member apply these rules.

### 47. Privacy policy

- **Opened with:** nothing.
- **Data:** the policy text shipped with the app.
- **Navigates to:** nowhere beyond back.

### 48. Terms of service

- **Opened with:** nothing.
- **Data:** the terms text shipped with the app.
- **Navigates to:** nowhere beyond back.

### 49. About and help

- **Opened with:** nothing.
- **Data:** app name, version, and short help copy.
- **Navigates to:** Privacy policy, Terms of service.

### 50. Blocked accounts

- **Opened with:** nothing.
- **Data:** public profiles the user has blocked.
- **Navigates to:** Person profile. Unblock stays on this screen.

### 51. Delete account

- **Opened with:** nothing.
- **Data:** a confirmation the user must enter. The session ends when deletion succeeds.
- **Navigates to:** Welcome after the account is deleted.

### 52. Report

- **Opened with:** target type and target id. Target types: user, group, space, post, poll, message.
- **Data:** the target summary and the reason the user selects.
- **Navigates to:** back to the caller after submit.

## M. Home and global search

### 53. Home

Tab root, and the screen Splash opens when a session exists.

- **Opened with:** nothing. Uses the signed-in user.
- **Data:** user name and photo, unread notification count, a preview of the user’s groups, a preview of followed spaces, Suggested groups, Suggested spaces, and upcoming events for the user’s groups.
- **Navigates to:** Search, Notifications, Meet People, Group profile, Space detail, Event detail. The shell tabs open Spaces, Groups, Wallet, and Profile.

### 54. Search

One search across people, groups, and spaces. People results follow Privacy settings for who can be found. Searching posts and events is out of v1.

- **Opened with:** nothing. Optional initial query when a caller has one.
- **Data:** the query, and paginated results split by people (public profile), groups (id, name, image, privacy), and spaces (id, name, image).
- **Navigates to:** Person profile, Group profile, Space detail, Meet People.
