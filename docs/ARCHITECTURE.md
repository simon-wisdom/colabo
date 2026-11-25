# Colabo Frontend Architecture

Flutter, MVVM, Provider. Frontend only, built against mock data and ready for backend integration.

## 1. Purpose
How the Colabo mobile frontend is structured, how data flows, and how a backend team connects real services without changing the UI. Reference for developers and for Cursor.

## 2. Product scope
- Group-based and channel-based. Users join Groups, follow Spaces, meet people.
- NO one-on-one chats, NO status, NO stories, NO personal posts. Content is posted only in Groups (chat) and Spaces (owner/admin posts).
- Five bottom tabs: Home, Spaces, Groups, Wallet, Profile. Meet People is reached from Home and Search.
- Auth: sign up, login (phone + OTP), persistent session, logout.
- Wallet: balance, fund, withdraw, transaction history only.
- Meet People: Follow and Add to Group only. NO connection requests in v1.
- Out of v1 (added last): Secret Rooms, group finance (Ajo, contributions, savings, donations), voice rooms.
- Frontend only. No backend, real payments or real-time services are built here.

## 3. Core principles
1. Screens never know where data comes from. They talk to ViewModels, which talk to repository interfaces.
2. Mock now, remote later. Each repository has an interface, a mock and a remote implementation.
3. Models are the data contract. All models live in lib/data/models with fromJson and toJson.
4. The frontend never decides money or permissions. Balances, fees, payment success, votes and earnings come from the backend.
5. Reuse before writing. Widgets used in more than one feature live in core/components.
6. Every screen handles four states: loading, error, empty, data.

## 4. Layers
View (screen, widgets) -> ViewModel (ChangeNotifier via Provider) -> Repository interface -> Mock repository (JSON assets) or Remote repository (ApiClient).

- View: layout and forwarding taps. No repository calls, no business logic.
- ViewModel: screen state, validation, calling repositories. No widgets.
- Repository interface: defines what the app needs from data.
- Mock repository: fake data from JSON assets.
- Remote repository: calls the backend through ApiClient.
- Models: typed, immutable data with JSON conversion.

## 5. Folder structure
```
lib/
  main.dart
  app/                 app.dart, di.dart, router/, theme/
  core/
    components/        buttons, inputs, avatars, cards, chat, media,
                       feedback, indicators, states, layout, money
    config/            env.dart (baseUrl, useMock flag)
    constants/ utils/
    models/            media_file.dart, money.dart
    network/           api_client, api_exception, token_storage
    result/            result.dart, async_state.dart
  data/
    models/            user, group, message, poll, poll_option, event,
                       transaction, bank_account, space, app_notification
    repositories/
      interfaces/ mock/ remote/
    services/          storage, image_picker, notification
  features/
    authentication/ home/ spaces/ groups/ chat/ meet_people/ events/
    streaks/ polls/ wallet/ notifications/ profile/ settings/
    (later: secret_rooms/ group_finance/)
      each contains: viewmodels/, views/, widgets/
assets/                mock_data/, fonts/, images/
docs/                  API_CONTRACT.md, ARCHITECTURE.md, SCREEN_INVENTORY.md
test/
```
Folder rules:
- Dependency direction: features -> data -> core. core never imports features. data never imports features.
- All models are in data/models so the backend team sees one contract.
- Create repository, mock and feature files only when that feature is built (models and interfaces are the exception: created together in Section A).
- A widget starts in its feature's widgets folder. If a second feature needs it, move it to core/components.

## 6. Backend integration contract
Backend developers need:
1. Models with fromJson and toJson (the exact data shape each screen expects).
2. Repository interfaces (every action the app needs, e.g. getGroups, sendMessage, votePoll).
3. docs/API_CONTRACT.md: per screen, the data it needs, actions that trigger requests, states handled. Unconfirmed endpoints are marked "proposed". The frontend does not invent endpoints as fact.

Switching to the backend: complete the remote repository classes and set useMock to false in core/config/env.dart. The UI does not change.

ApiClient holds the base URL and attaches the auth token. A 401 clears the session and returns to Login. API secrets are never stored in the app.

## 7. State management
- Provider with ChangeNotifier ViewModels.
- Each ViewModel exposes an AsyncState (loading, error, empty, data).
- Repositories are injected by constructor, registered in app/di.dart.
- Screens pass IDs, not whole objects.
- Growing lists (chat, feeds, people) support pagination and pull to refresh.

## 8. Navigation
- Central router with named routes (route_names.dart).
- Five-tab shell using the shared bottom_nav_bar component.
- Router guard: no session -> Welcome. Valid session blocks auth screens.

## 9. Authentication and session
Screens: splash, welcome, sign up, login, OTP, username, profile setup.
1. User enters phone number and receives an OTP.
2. On success the backend returns a token, saved via token_storage (secure storage).
3. On app start the splash screen reads the token and routes to Home or Welcome.
4. Logout clears the token and local session. A 401 triggers the same flow.

Auth repository: signUp, login, verifyOtp, resendOtp, logout, getSession, isUsernameAvailable. The mock accepts any OTP, is labelled mock, and still stores a fake token so stay-logged-in can be tested.

## 10. Groups, chat, Spaces, Meet People
- Group chat: Message has groupId and senderId only. No recipient or conversation concept.
- Live messages: chat repository exposes a Stream. Mock emits fake messages; backend supplies WebSocket later.
- Spaces: owners and admins publish posts and polls. Followers react, comment when enabled, vote.
- Meet People: person cards offer Follow, Add to Group, View Profile. No Message button, no connection requests. Phone numbers and private details are never shown. An invited person must accept before joining a private Group.

## 11. Polls
- Group and Space polls share models, ViewModel and widgets. Poll screens take a target id.
- Free and paid voting in the interface. For paid polls the app shows price, fee and total (fee_summary) before confirmation and submits only after the backend confirms payment.
- The frontend never calculates real earnings or fees.

## 12. Wallet
Screens: wallet, fund, withdraw, transaction history, transaction detail.

Funding: initiateFunding(amount) -> open provider checkout -> getFundingStatus(reference) -> show Pending / Successful / Failed from the backend only.
Withdraw: pick bank + account number -> resolveAccount (show returned name) -> withdraw(amount, bankAccount) -> Pending until the backend confirms.

Repository: getBalance, getTransactions, initiateFunding, getFundingStatus, getBanks, resolveAccount, withdraw.

Rules: amounts are integer kobo, formatted only by money_text. No card details or provider secret keys in the app. Never update the balance locally; refetch it. Mock wallet shows a clear test mode label.

## 13. Reusable components
- buttons: primary_button, secondary_button, icon_action_button
- inputs: app_text_field, search_field, otp_input
- avatars: profile_avatar, group_avatar
- cards: space_card, person_card, event_card, poll_card, group_tile
- chat: message_bubble
- media: image_preview, image_picker_sheet
- feedback: app_dialog, app_bottom_sheet, app_snackbar
- indicators: notification_badge, streak_indicator, progress_bar
- states: loading_state, empty_state, error_state
- layout: app_scaffold, section_header, bottom_nav_bar
- money: money_text, fee_summary
- add when needed: interest_chip, settings_tile, countdown_timer, poll_option_bar

Components take data and callbacks. They never call repositories or ViewModels, and take all colours and text styles from the theme.

## 14. Design system
- Midnight #111426: main dark background
- Electric Purple #8157FF: primary brand and actions
- Neon Cyan #22D3EE: active states and highlights
- Lime #B7F34A: success and positive indicators
- Surface #20243A: cards and panels
- Cloud White #F4F5FA: main text, light mode background
- Dark mode default, optional light mode. Red only for errors and destructive actions.
- Inter or Manrope. Card radius 14 to 20 px. No hardcoded colours in components.

## 15. Images and media
- image_picker_service handles gallery and camera.
- Show a preview before submission. Handle denied permission, cancel, unsupported file, upload error.
- Compress or resize before upload.
- A locally selected image is not uploaded. Storage and delivery are backend responsibilities.

## 16. What is real and what is not
Built and working with mock data: all screens, navigation, forms and validation, group chat interface, polls, events, countdowns, streak display, wallet screens, notification screens.

Needs backend or third parties: real auth and OTP delivery, real-time messaging, image uploads, real payments and withdrawals, push notifications, search, moderation, report and block handling.

Before public release: app stores require reporting and blocking of users and content, a privacy policy and in-app account deletion. Paid features need legal and regulatory review.

## 17. Build order (one section at a time, finish and lock before moving on)
Each section is done only when: all screens are built and connected; loading, error, empty and data states work; forms are validated; it runs on the emulator; `flutter analyze` is clean; it is written into API_CONTRACT.md. Locked sections are not edited except by deliberate change request.

- A. Setup and contract: screen inventory, all models, all repository interfaces
- B. Core: theme, infrastructure, ALL shared components, temporary component gallery
- C. Router, shell, auth (tabs show "coming soon", replaced later)
- D. Polls
- E. Events
- F. Wallet
- G. Spaces
- H. Groups (list, create, profile, settings, members, streaks)
- I. Group chat
- J. Meet People
- K. Notifications
- L. Profile and Settings
- M. Home and global search
- N. Testing pass
- O. Later: Secret Rooms, group finance

(Current section and working rules live in .cursor/rules/04-current-phase.mdc.)

## 18. Rules for AI-assisted development
- Inspect existing code before changing anything.
- Never rebuild the whole app. Never delete working features without permission.
- Check core/components before writing a new widget.
- Follow this structure and the colour palette.
- Mock data stays separate from remote code. Do not invent endpoints or put secrets in the app.
- Do not calculate money, fees, votes or earnings in the client.
- Never show a payment as successful until the backend confirms it.
- No dead buttons.
- Do not add dependencies without a reason.

## 19. Open decisions
- Confirm the payment provider and whether the backend team supplies an OpenAPI spec. If so, models and the API client can be generated from it.
