# Colabo API contract (v1)

Everything here is **proposed** until the backend team confirms it. The frontend does not invent endpoints. Data shapes are in `docs/MODELS.md`. The methods the app needs are in `docs/REPOSITORIES.md`. This file records, per section, what the app expects from the server.

## Conventions

- **Base URL:** passed at build time with `--dart-define=API_BASE_URL=...`. Mock mode is the default (`USE_MOCK=true`). Real mode: `--dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://...`.
- **Format:** JSON, `snake_case` keys, ISO 8601 UTC dates, money as integer kobo.
- **Auth:** `Authorization: Bearer <access token>` on every request after login.
- **Errors:** a non-2xx status with a body like `{ "message": "Human readable text", "details": { } }`. `message` is shown to the user for 400, 409 and 422. Other statuses use friendly text in the app.
- **Status mapping:** 401 unauthorized, 403 forbidden, 404 not found, 400/409/422 validation, 5xx server error.
- **401:** the app clears the session and opens Login with an "expired" notice. Endpoints where a bad credential is a normal answer (for example a wrong OTP) must answer 422, not 401, or the user is logged out.
- **Pagination:** list calls accept a `cursor` query value and return `{ "items": [], "has_more": false, "next_cursor": null }`.
- **Uploads:** `multipart/form-data` with a `file` field. The server returns a `MediaFile` with a `url`. Other calls then refer to that file.

## Sections

- A. Models and repository interfaces: see `docs/MODELS.md` and `docs/REPOSITORIES.md`.
- B. Core: no endpoints.
- C. Authentication and session: below.
- D. Polls: below.

## C. Authentication and session

Repository methods: `AuthRepository` (all), `UserRepository.updateMyProfile`, `MediaRepository.upload`. Paths are for the backend team to define; the app only needs the behaviour below.

### Flow

Sign up: phone number, then OTP, then username, then profile (name, photo, bio, interests), then the notification permission screen, then Home. Login: phone number, then OTP, then Home.

| Step | Method | Sends | Returns | Errors |
| --- | --- | --- | --- | --- |
| Ask for a code | `requestOtp` | phone number (international format, for example +2348012345678), `is_sign_up` | nothing | 422 sign up when the account already exists. 422 login when no account exists. 429 may be used for too many requests. |
| Resend the code | `resendOtp` | phone number | nothing | 429 for too many requests |
| Check the code | `verifyOtp` | phone number, 6-digit code | `AuthSession`: `access_token`, optional `refresh_token`, `user`, `is_new_user` | 422 for a wrong or expired code (not 401) |
| Username free? | `isUsernameAvailable` | username | boolean | |
| Set the username | `setUsername` | username | `User` | 422 when taken |
| Restore on app start | `restoreSession` | stored token | `User`, or null when the token is missing or no longer valid | 401 means the token is invalid |
| Log out | `logout` | | nothing | |
| Delete account | `deleteAccount` | | nothing | |
| Save the profile | `updateMyProfile` | any of display name, username, bio, interests, photo (an uploaded `MediaFile`) | `User` | 422 |
| Upload a photo | `MediaRepository.upload` | one image file | `MediaFile` with `url` | 422 for an unsupported file, 413 for too large |

### Notes for the backend team

- **OTP delivery** needs an SMS provider. The app does not send SMS.
- **Username rules** (also checked in the app): 3 to 20 characters, starts with a letter, letters, numbers and underscores only. Compare case-insensitively.
- **Display name:** 2 to 40 characters. **Bio:** up to 160 characters. **Interests:** up to 5.
- **Photos:** the app resizes to at most 1600 px and compresses (quality 85) before upload. Accepted types: JPG, PNG, WebP, HEIC.
- **Resuming sign-up:** a user with an empty `username` resumes at the username step; a user with an empty `display_name` resumes at the profile step. The notification screen is not resumed.
- **Notification permission** is a device setting. The app only explains and asks. Registering the device for push is `NotificationRepository.registerDeviceToken` (section K).
- **Token storage:** the access token is kept in secure storage on the device.

### Mock behaviour (mock mode only)

Any 6-digit code works except `000000`. Accounts are kept on the device so staying logged in survives app restarts. The usernames admin, colabo, support, simon and ada are always taken. The Profile tab placeholder has a temporary Log out button until Settings exists (section L).

## D. Polls

Repository: `PollRepository`. Paths are for the backend team to define. The app only displays what the server returns: the server applies the voting rules and calculates fees, totals, counts and percentages. The app never calculates them.

### Calls

| Call | Method | Sends | Returns | Errors |
| --- | --- | --- | --- | --- |
| List polls | `getPolls` | `target_type` (group or space), `target_id`, `cursor` | `Paged<Poll>` | |
| One poll | `getPoll` | poll id | `Poll` as the signed-in user sees it (`status`, `can_edit`, `my_vote_count`, `my_voted_option_ids`) | 404 |
| Fee preview | `getPublishPreview` | `price_per_vote` (kobo) | `PollPublishPreview`: price, fee and estimated proceeds per vote | 422 for a price out of range |
| Create | `createPoll` | `PollDraft` | `Poll` | 422 |
| Edit | `updatePoll` | poll id, `PollDraft` | `Poll` | 422 when not the creator or the poll already has votes |
| Free vote | `voteFree` | poll id, `option_ids` | updated `Poll` | 422 |
| Paid quote | `getVoteQuote` | poll id, `option_ids` | `VoteQuote`: `price`, `fee`, `total` for the whole vote | 422 |
| Paid vote | `confirmPaidVote` | poll id, `option_ids` | `VoteReceipt` after the payment is confirmed | 422, including `details.code` = `insufficient_balance` |

### Rules the server must apply

- A poll belongs to a group or a Space (`target_type`, `target_id`). The same poll screens are used for both.
- 2 to 6 answers. Question up to 140 characters. Description is optional. A main image and an image per answer are optional. Images are uploaded first (see the upload note above) and sent as `MediaFile`.
- `closes_at` must be in the future. After it the poll is `closed`: results show, voting is refused. `can_edit` is true only for the creator, while the poll is open and has no votes.
- `votes_per_user` is the total number of votes one person may cast (counted per answer chosen). A single-answer poll takes one answer per vote. A multiple-answer poll (`allows_multiple`) takes several answers in one vote, up to the votes the person has left. Free single-answer polls use 1.
- Duplicate votes: the same answer cannot be sent twice in one vote. The server stops a person going over `votes_per_user`.
- Free polls: `price_per_vote`, `fee_per_vote` and `total_per_vote` are null.
- Paid polls: `price_per_vote` is entered by the creator. Proposed limits: from 5,000 to 10,000,000 kobo (₦50 to ₦100,000). The server returns `fee_per_vote` and `total_per_vote` (price plus fee). A paid vote of N answers costs N times these amounts.
- A paid vote is paid from the voter's personal Colabo wallet. The vote counts, and the receipt is returned, only after the payment is confirmed. If the balance is too low, answer 422 with `details.code = insufficient_balance` and change nothing.
- Poll earnings are credited to the creator's personal wallet after fees and checks (group wallets come later). Transactions of type `vote_payment` (voter) and `poll_earnings` (creator) carry the `poll_id`.
- Results (`vote_count`, `vote_percentage`, `total_votes`) never include who voted.
- Paid voting may have legal and regulatory implications. Get Nigerian legal advice before enabling real-money voting.

### Mock behaviour (mock mode only)

Mock polls come from `assets/mock_data/polls.json`. The mock wallet starts with ₦5,000 and the Colabo fee is 10% of the price. Votes made in mock mode last until the app restarts. The Profile tab placeholder has a temporary "Open polls (dev)" button until Groups and Spaces host the poll screens.
