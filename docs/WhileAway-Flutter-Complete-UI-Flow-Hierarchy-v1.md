# WhileAway Flutter Mobile — Complete User UI Flow Hierarchy v1

**Purpose:** Full mobile UI hierarchy for Flutter implementation.  
**Source of truth:** WhileAway v7.0.2 existing behavior + approved production upgrades.  
**Target navigation:** `Home · Memories · Create · Chat · Us`

## Legend

- **[P]** = Preserve an existing v7.0.2 feature/behavior.
- **[U]** = Approved production/mobile UX upgrade.
- **→ Screen** = navigate to another full screen.
- **↳ Sheet** = open bottom sheet.
- **↳ Dialog** = open modal/dialog.
- **⚡ Action** = execute an action and remain in the same context.
- **↩ Back** = return to previous screen.
- **◇ State** = screen/state variant rather than a separate feature.
- **Deep link** = user can arrive from push notification or external invite link.

---

# 0. APPLICATION ROOT

```text
WhileAway App
│
├── 0.1 Splash / Launch Router
│   ├── No saved session
│   │   └── → Welcome / Auth Entry
│   │
│   ├── Saved session exists
│   │   ├── Network available
│   │   │   ├── Session valid
│   │   │   │   ├── App lock disabled → Main App / Home
│   │   │   │   └── App lock enabled → Unlock App
│   │   │   ├── Session expired → Sign In
│   │   │   └── Account/space unavailable → Account/Space State
│   │   └── Network unavailable
│   │       └── → Offline Startup State
│   │           ├── Retry → Launch Router
│   │           └── Continue with cached safe data [U]
│   │
│   └── Incoming deep link
│       ├── Invite link → Join Invite Preview
│       ├── Notification → Notification target
│       ├── Chat notification → Chat
│       ├── Ping → Ping detail
│       ├── Incoming call → Incoming Call
│       └── Time Capsule ready → Capsule Reveal
│
└── 0.2 Global App Lock [U]
    ├── Face ID / Fingerprint → Home
    ├── Use PIN → PIN Entry
    ├── Forgot app PIN → Re-authenticate account
    └── Sign out → Sign In
```

---

# 1. UNAUTHENTICATED / AUTH FLOW

## 1.1 Welcome / Auth Entry

Main purpose: first screen for signed-out users.

```text
Welcome
│
├── Tap "Sign in"
│   └── → Sign In
│
├── Tap "Create our space"
│   └── → Create Account / Space
│
├── Tap "Join my partner"
│   └── → Join Invite
│
├── Tap "Privacy"
│   └── → Privacy Policy
│
└── Tap "Terms"
    └── → Terms of Service
```

---

## 1.2 Sign In [P]

```text
Sign In
│
├── Username field
│   └── ⚡ Type username
│
├── Password field
│   ├── ⚡ Type password
│   └── Tap eye icon → Show / hide password
│
├── Tap "Sign in"
│   ├── Valid credentials
│   │   ├── App lock configured → Unlock App
│   │   └── → Home
│   │
│   ├── Invalid credentials
│   │   └── ◇ Inline error: Invalid credentials
│   │
│   ├── Too many attempts
│   │   └── ◇ Rate-limit state + retry time
│   │
│   └── Network error
│       └── ◇ Retry state
│
├── Tap "Forgot password?"
│   └── → Recovery Reset
│
├── Tap "Create account"
│   └── → Create Account / Space
│
├── Tap "Join invite"
│   └── → Join Invite
│
└── System back
    └── → Welcome
```

---

## 1.3 Create Account / Create Private Space [P]

### Step 1 — Personal account

```text
Create Account
│
├── Display name
├── Username
├── Password
│   └── Eye icon → Show/hide
├── Password requirements helper
├── Terms checkbox
│   ├── Tap Terms → Terms
│   └── Tap Privacy → Privacy
│
└── Tap "Continue"
    ├── Validation fail → Inline field errors
    ├── Username already used → Username error
    └── Valid → Create account + private space transaction
```

### Step 2 — Recovery Code [P]

```text
Recovery Code
│
├── Tap "Copy"
│   └── ⚡ Copy code
│
├── Tap "I saved it"
│   └── → First-Time Space Setup
│
└── Attempt to leave before acknowledgement
    └── ↳ Dialog "Save your recovery code first"
```

### Step 3 — First-Time Space Setup [U]

```text
First-Time Space Setup
│
├── Space name
├── Relationship start date
├── Special-day label
├── Timezone
│
├── Tap "Skip for now"
│   └── → Home
│
└── Tap "Save & continue"
    └── → Invite Partner
```

### Step 4 — Invite Partner [P/U]

```text
Invite Partner
│
├── Tap "Create invite"
│   └── ⚡ Generate 7-day invite code
│
├── Invite generated
│   ├── Tap "Copy code" → Copy
│   ├── Tap "Share invite" → Native share sheet
│   ├── Tap "Copy link" → Copy deep link
│   ├── Tap "Regenerate" → Confirm → New invite
│   └── Tap "Do this later" → Home
│
└── Partner joins
    └── ◇ Connected success → Home
```

---

## 1.4 Join Invite [P]

Entry paths:
- Auth screen
- Shared invite link
- Pasted invite code

```text
Join Invite
│
├── Invite code field
│   └── Type/paste → Automatic invite lookup
│
├── Valid invite
│   └── ◇ Invite Preview
│       ├── Space name
│       ├── Inviter identity
│       └── Expiry info
│
├── Invalid invite
│   └── ◇ Invalid Invite State
│
├── Expired invite
│   └── ◇ Expired Invite State
│
├── Full space
│   └── ◇ Space Full State
│
└── Valid invite → account fields
    ├── Display name
    ├── Username
    ├── Password
    ├── Terms checkbox
    └── Tap "Join private space"
        ├── Validation error → Inline errors
        ├── Username taken → Error
        ├── Invite became invalid → Invite error
        └── Success
            └── → Recovery Code
                └── "I saved it"
                    └── → Home
```

---

## 1.5 Recovery Reset [P]

```text
Recovery Reset
│
├── Username
├── Recovery code
├── New password
├── Eye icon → Show/hide new password
│
└── Tap "Reset password"
    ├── Invalid recovery credentials → Error
    ├── Weak password → Validation
    ├── Too many attempts → Rate-limit state
    └── Success
        ├── Revoke all existing sessions
        ├── Rotate recovery code
        └── → New Recovery Code
            ├── Copy
            └── "I saved it"
                └── → Sign In with username prefilled
```

---

# 2. MAIN APP SHELL

## 2.1 Primary Bottom Navigation

```text
Bottom Navigation
│
├── Home
│   └── → Home
│
├── Memories
│   └── → Memories
│
├── Create (+)
│   └── ↳ Create Type Sheet
│
├── Chat
│   └── → Private Chat
│
└── Us
    └── → Us Hub
```

Persistent global elements when relevant:

```text
Global
│
├── Top-right Notifications icon
│   └── → Notifications
│
├── Partner status avatar
│   └── → Partner / Us detail
│
├── Active Together mini-player
│   ├── Play/Pause
│   ├── Back 10s
│   ├── Forward 10s
│   ├── Tap body → Together Room
│   └── Close → Confirm stop → Stop room
│
├── Active call mini-state [U]
│   └── Tap → Active Call
│
└── Toast/Snackbar
    ├── Tap action when present
    └── Swipe/dismiss
```

---

# 3. HOME

## 3.1 Home [P, redesigned mobile UX]

```text
Home
│
├── Partner Card
│   ├── Tap partner avatar/name
│   │   └── → Partner Detail / Us
│   ├── Tap "Ping"
│   │   └── ↳ Send Ping Sheet
│   └── Tap status
│       └── → Partner Detail / presence information
│
├── Together Streak Card
│   ├── Not checked in
│   │   └── Tap "Check in"
│   │       └── ⚡ Save today's check-in
│   │           └── ◇ Checked-in state
│   └── Already checked in
│       └── Tap → → Streak Detail [U]
│
├── Anniversary / Special Day Card
│   └── Tap
│       └── → Relationship Details
│
├── Latest Memory Card
│   └── Tap
│       └── → Memory Detail
│
├── "See all memories"
│   └── → Memories
│
├── Quick Action: Save a moment
│   └── ↳ Create Type Sheet
│
├── Quick Action: Chat
│   └── → Chat
│
├── Quick Action: Ping
│   └── ↳ Send Ping Sheet
│
├── Quick Action: Together
│   └── → Together Room
│
├── Active trial banner [P]
│   └── Tap
│       └── → Plans & Billing
│
├── Partner not joined state
│   ├── Tap "Invite partner"
│   │   └── → Partner & Shared Space → Invite
│   └── Dismiss helper
│
└── Pull to refresh [U]
    └── ⚡ Refresh home data
```

---

# 4. MEMORIES

## 4.1 Memories Main [P/U]

Default mobile screen:

```text
Memories
│
├── Header search icon
│   └── → Memory Search
│
├── Filter icon
│   └── ↳ Memory Filter Sheet
│
├── View switch
│   ├── Timeline
│   └── Gallery [U]
│
├── Memory Card
│   └── Tap → Memory Detail
│
├── Locked Time Capsule Card
│   └── Tap → Locked Capsule Detail
│
├── Highlight Card
│   └── Tap → Memory Detail
│
├── Floating/Create button
│   └── ↳ Create Type Sheet
│
└── Empty state
    └── "Save your first moment" → Create Type Sheet
```

---

## 4.2 Memory Search [P/U]

```text
Memory Search
│
├── Search field
│   └── ⚡ Search title/body/tags
│
├── Filter
│   └── ↳ Filter Sheet
│
├── Result
│   └── Tap → Memory Detail
│
├── Clear
│   └── ⚡ Reset query
│
└── No results
    └── ◇ Empty Search State
```

---

## 4.3 Memory Filter Sheet [P/U]

```text
Filter Memories
│
├── Author
│   ├── Both
│   ├── Me
│   └── Partner
│
├── Type
│   ├── All
│   ├── Moment
│   ├── Letter
│   ├── Love Note
│   ├── Promise
│   ├── Milestone
│   └── Time Capsule
│
├── Mood
├── Category
├── Date range [U]
├── Highlight only [U]
│
├── Reset
│   └── ⚡ Clear filters
│
└── Apply
    └── ↩ Memories with filter chips
```

---

# 5. CREATE / SAVE A MOMENT

## 5.1 Create Type Sheet

Tap center `+` from bottom navigation:

```text
Create
│
├── Moment
│   └── → Memory Composer (Moment)
│
├── Letter
│   └── → Memory Composer (Letter)
│
├── Love Note
│   └── → Memory Composer (Love Note)
│
├── Promise
│   └── → Memory Composer (Promise)
│
├── Milestone
│   └── → Memory Composer (Milestone)
│
└── Time Capsule
    └── → Memory Composer (Capsule)
```

---

## 5.2 Memory Composer [P]

Common controls:

```text
Memory Composer
│
├── Back
│   ├── No unsaved edits → Back
│   └── Unsaved edits → ↳ Save Draft / Discard / Continue Editing
│
├── Type selector
│   └── ↳ Change Type Sheet
│
├── Title
├── Body
├── Mood
│   └── ↳ Mood Sheet
├── Category
│   └── ↳ Category Sheet
├── Tags [P]
│   └── Add/remove tags
├── Date / occurred at
│   └── ↳ Date picker
├── Highlight toggle
├── Notify partner toggle
│
├── Add media
│   └── ↳ Media Source Sheet
│       ├── Camera [U]
│       ├── Photo Library
│       ├── Audio / Voice [P/U]
│       └── Files if allowed [U]
│
├── Attached media
│   ├── Tap → Preview
│   └── Remove → Remove attachment
│
├── Time Capsule only
│   └── Unlock date/time
│       └── ↳ Date & Time picker
│
├── Save draft
│   └── ⚡ Save draft → Draft saved state
│
└── Publish
    ├── Validation errors → Inline errors
    ├── Upload in progress → Progress state
    ├── Upload failed → Retry / remove
    └── Success
        └── → Memory Detail
```

---

## 5.3 Drafts [P]

Accessible from Memories > filter/section or composer.

```text
Drafts
│
├── Draft row
│   └── → Edit Memory Composer
│
├── Swipe / menu
│   ├── Delete → Confirm → Delete
│   └── Publish → Publish
│
└── Empty
    └── ◇ No drafts state
```

---

# 6. MEMORY DETAIL

## 6.1 Normal Memory Detail [P]

```text
Memory Detail
│
├── Back
│   └── → Previous list
│
├── Media
│   └── Tap → Fullscreen Media Viewer
│
├── Author
│   └── Tap → Partner/Profile detail
│
├── Reaction ❤️ / 🥹 / ✨ / 🫶
│   └── ⚡ Add/change own reaction
│
├── Replies
│   ├── Reply field
│   │   └── Send → Add reply
│   └── Own reply menu
│       └── Delete → Confirm → Delete reply
│
├── More menu (only own editable memory)
│   ├── Edit
│   │   └── → Memory Composer in edit mode
│   └── Delete
│       └── ↳ Delete Confirmation
│           ├── Cancel
│           └── Delete permanently → Memories
│
└── Draft memory
    └── "Publish draft"
        └── ⚡ Publish → Memory Detail
```

---

## 6.2 Locked Time Capsule [P]

```text
Locked Capsule
│
├── Shows title / author / unlock date / countdown
│
├── Tap notification reminder setting [U]
│   └── ↳ Reminder options
│
├── Own capsule menu
│   ├── Edit unlock date (if allowed by product rule)
│   └── Delete → Confirm
│
└── Unlock time reached
    └── → Capsule Ready State
```

---

## 6.3 Capsule Reveal [P/U]

```text
Capsule Ready
│
├── Tap "Open together"
│   └── → Reveal Animation
│       └── → Revealed Memory Detail
│
└── Back
    └── Capsule remains unopened/read state as designed
```

---

## 6.4 Fullscreen Media Viewer [U]

```text
Media Viewer
│
├── Swipe left/right
├── Pinch zoom for photo
├── Play/pause video/audio
├── Share/export only if product privacy rules allow
├── Download/save if allowed [U]
└── Close → Memory Detail
```

---

# 7. CHAT

## 7.1 Private Chat [P/U]

```text
Chat
│
├── Partner header
│   ├── Avatar/name → Partner Detail
│   ├── Online indicator → presence info
│   ├── Audio call icon → Start Audio Call
│   └── Video call icon → Start Video Call
│
├── Ping shortcut
│   └── ↳ Send Ping Sheet
│
├── Message bubble
│   ├── Swipe right → Reply
│   ├── Long press → Message Actions Sheet
│   ├── Tap media → Media Viewer
│   └── Tap reply quote → Scroll/open referenced message
│
├── Composer
│   ├── Text field
│   │   ├── Type → typing event
│   │   └── Send → sending → sent/delivered/read
│   │
│   ├── Attachment button
│   │   └── ↳ Attachment Sheet
│   │
│   ├── Voice button [U]
│   │   └── → Voice Recording State
│   │
│   └── Reply preview
│       └── X → Cancel reply
│
├── Scroll to unread marker
├── Load older → pagination
├── Search icon [U]
│   └── → Chat Search
│
├── Failed message
│   ├── Retry
│   └── Delete
│
└── Empty state
    └── "Say hello" focuses composer
```

---

## 7.2 Message Actions Sheet [P/U]

```text
Message Actions
│
├── Reply → Composer reply state
├── React [U] → Reaction picker
├── Copy → Copy text
├── View media → Media Viewer
├── Delete (own message only) → Confirm → Delete
└── Cancel
```

---

## 7.3 Attachment Sheet [P/U]

```text
Share in Chat
│
├── Camera
├── Photo/Video Library
├── File if supported
├── Share a Memory [U]
└── Cancel
```

After selecting:

```text
Attachment Preview
│
├── Remove
├── Add caption/message
└── Send
    ├── Upload progress
    ├── Retry on fail
    └── Message sent
```

---

## 7.4 Voice Recording [U]

```text
Voice Recording
│
├── Hold/tap record
├── Timer + waveform
├── Cancel
├── Stop
│   └── → Voice Preview
│       ├── Play
│       ├── Delete
│       └── Send
└── Permission denied
    └── → Microphone Permission State
```

---

## 7.5 Chat Search [U]

```text
Chat Search
│
├── Query
├── Date filter
├── Media-only filter
├── Result
│   └── Tap → Chat positioned at message
└── No results
```

---

# 8. PINGS / ALERTS

## 8.1 Send Ping Sheet [P]

Types preserved:

```text
Sweet Ping
Miss You
Thinking of You
Love Tap
Hug Me
Sweet Dreams
Notify
Need Attention
Call Me
Emergency
```

Flow:

```text
Send Ping
│
├── Choose ping type
│   └── ⚡ Selected state
│
├── Optional message
│   └── Character count up to 280
│
├── Cancel
│   └── Close
│
└── Send
    ├── Partner missing → Disabled / explanation
    ├── Cooldown/rate limit → Wait state
    ├── Success → Ping sent snackbar
    └── Failure → Retry
```

Emergency must use serious visual language.

---

## 8.2 Notifications / Ping Centre [P/U]

Accessible from top notification icon or deep link.

```text
Notifications
│
├── Notification card
│   ├── Tap → Mark read + open target
│   ├── Reaction → ⚡ React to notification
│   └── More
│       └── Delete
│
├── "Mark all read"
│   └── ⚡ Mark all read
│
├── "Clear read"
│   └── Confirm if desired → Delete read entries
│
├── "Send Ping"
│   └── ↳ Send Ping Sheet
│
├── Notification Settings
│   └── → Notification Preferences
│
└── Empty state
    └── ◇ No alerts yet
```

---

# 9. TOGETHER

## 9.1 Together Entry / Hub [P/U]

Accessible:
- Home quick action
- Us hub
- active mini-player

```text
Together
│
├── No entitlement
│   └── → Together Locked State
│       ├── View plans → Plans
│       └── Back
│
├── No media loaded
│   ├── Watch Together
│   ├── Listen Together
│   └── Provider selection
│
└── Media loaded
    └── → Active Together Room
```

---

## 9.2 Choose Provider [P]

```text
Choose Provider
│
├── YouTube
├── YouTube Music
├── Spotify
├── SoundCloud
├── Direct Video
└── Direct Audio
```

Then:

```text
Load Shared Media
│
├── URL
├── Room title
├── Provider hint
└── "Load for both of us"
    ├── Invalid provider/link → Error
    ├── Plan limit → Upgrade state
    └── Success → Active Together Room
```

---

## 9.3 Active Together Room [P/U]

```text
Together Room
│
├── Partner status
│   └── Tap partner → Partner Detail
│
├── Media player
│   ├── Play/Pause
│   ├── Seek -10s
│   ├── Seek +10s
│   ├── Fullscreen
│   └── Native/provider controls when applicable
│
├── Sync controls
│   ├── Enable sync
│   └── Sync now
│
├── Stop
│   └── Confirm → Stop shared media
│
├── Audio Call
│   └── → Audio Call
│
├── Video Call
│   └── → Video Call
│
├── Usage / free limit
│   ├── Within limit → Progress
│   └── Limit reached
│       └── View plans → Plans
│
├── Room Chat
│   ├── Type + Send
│   └── "Open all" → Chat
│
└── Back to other tab
    └── Room continues via mini-player where provider permits
```

---

## 9.4 Together Reconnect States [U]

```text
Together
│
├── Partner reconnecting
├── Media provider unavailable
├── Sync drift detected
│   └── "Resync" → Sync now
├── Unsupported URL
├── Provider autoplay blocked
│   └── "Tap to continue"
└── Network lost
    └── Retry / preserve room state
```

---

# 10. CALLS

## 10.1 Start Audio/Video Call [P]

From Chat, Together, Partner profile.

```text
Tap Audio/Video Call
│
├── Partner unavailable
│   └── ◇ Cannot start / send Call Me ping
│
├── Permission needed
│   └── → Permission Request
│
└── Permission granted
    └── → Outgoing Call
```

---

## 10.2 Outgoing Call [P/U]

```text
Outgoing Call
│
├── Ringing
│   ├── Partner answers → Active Call
│   ├── Partner rejects → Call Ended: Declined
│   ├── 30 sec timeout → Call Ended: Missed/No answer
│   └── Caller taps End → Call Ended
│
└── Connection error
    └── Retry / End
```

---

## 10.3 Incoming Call [P]

Can appear over any app screen / from push deep link.

```text
Incoming Call
│
├── Answer
│   ├── Permissions granted → Active Call
│   └── Permission needed → Permission flow → Active Call
│
├── Decline
│   └── Dismiss → Previous screen
│
└── Timeout
    └── Missed call notification
```

---

## 10.4 Active Audio Call [P/U]

```text
Audio Call
│
├── Mute / Unmute
├── Speaker / audio output
├── Switch output device if supported
├── Open Chat [U]
├── End Call
│   └── → Call Ended
├── Network interruption
│   └── ◇ Reconnecting
└── Call limit reached
    └── End + Plans prompt where applicable
```

---

## 10.5 Active Video Call [P/U]

```text
Video Call
│
├── Mute / Unmute
├── Camera on/off
├── Flip camera
├── Select camera where platform permits
├── Quality
│   ├── Data saver
│   ├── HD
│   └── Full HD
├── Speaker / audio route
├── Fullscreen
├── Love Studio / Effects
│   └── ↳ Effects Panel
├── Camera unavailable
│   └── Retry camera
├── End
│   └── → Call Ended
└── Network issue
    └── Reconnecting / quality state
```

---

## 10.6 Love Studio / Video Effects [P]

```text
Love Studio
│
├── Filters tab
│   └── Choose filter
├── Effects tab
│   └── Choose effect
├── Backgrounds tab
│   └── Choose background
├── Reset
│   └── Reset all
├── Apply
│   └── Apply + close panel
└── Close
    └── Close without changing unsaved selection as designed
```

---

## 10.7 Call Ended [U]

```text
Call Ended
│
├── Duration / reason
├── Call back
│   └── Start new call
├── Send message
│   └── → Chat
├── Send Ping
│   └── ↳ Ping Sheet
└── Done
    └── → Previous/Home
```

---

# 11. US HUB

## 11.1 Us Main [U, reorganizes existing pages]

```text
Us
│
├── Couple Header
│   ├── My Profile → Profile
│   ├── Partner Profile → Partner Detail
│   └── Edit shared details → Relationship Details
│
├── Relationship card
│   └── → Relationship Details
│
├── Together
│   └── → Together Room
│
├── Pings / Alerts
│   └── → Notifications
│
├── Appearance
│   └── → Appearance
│
├── Plan & Billing
│   └── → Plans & Billing
│
├── Settings
│   └── → Settings Hub
│
└── Privacy indicator
    └── → Privacy & Security overview
```

---

# 12. PROFILE

## 12.1 My Profile [P/U]

```text
My Profile
│
├── Profile photo
│   └── Tap "Change"
│       └── ↳ Photo Source
│           ├── Camera
│           └── Gallery
│               └── → Photo Crop Editor
│
├── Remove photo
│   └── Confirm → Remove
│
├── Display name
├── Bio
├── Private username (read-only)
│
└── Save
    ├── Valid → Update + snackbar
    └── Invalid → Inline error
```

---

## 12.2 Photo Crop Editor [P]

```text
Photo Crop Editor
│
├── Drag image
├── Pinch/slider zoom
├── Move X/Y
├── Rotate left
├── Rotate right
├── Reset
├── Cancel
└── Use this photo
    └── → My Profile preview
```

---

## 12.3 Partner Detail [P/U]

```text
Partner Detail
│
├── Avatar
├── Display name / username
├── Online/offline status
│
├── Ping
│   └── ↳ Send Ping
├── Chat
│   └── → Chat
├── Audio Call
│   └── → Call
├── Video Call
│   └── → Call
└── Shared-space actions
    └── → Partner & Shared Space settings
```

---

# 13. RELATIONSHIP / SHARED SPACE

## 13.1 Relationship Details [P/U]

```text
Relationship Details
│
├── Space name
├── Welcome message
├── Story started date
├── Special-day label
├── Tagline
├── Timezone
│
└── Save
    └── Update shared details
```

---

## 13.2 Partner & Shared Space [P/U]

```text
Partner & Shared Space
│
├── Partner connected
│   ├── View partner → Partner Detail
│   └── Disconnect / Leave → Destructive flow
│
├── Partner not connected + owner
│   ├── Create invite
│   ├── Copy invite
│   ├── Share invite
│   ├── Revoke invite [U]
│   └── Regenerate invite [U]
│
├── Non-owner without partner
│   └── Info: owner creates invite
│
└── Absence Mode
    ├── Toggle on → Start absence mode
    └── Toggle off → End absence mode
```

---

# 14. APPEARANCE

## 14.1 Appearance [P/U]

```text
Appearance
│
├── Shared Theme
│   ├── Theme card
│   │   ├── Unlocked → Select → Apply to both
│   │   └── Locked → Plans
│   ├── Accent color
│   ├── Card roundness
│   └── Save customization
│
├── Personal Background [P]
│   ├── Choose app background photo
│   │   └── Preview
│   ├── Remove
│   ├── Fit
│   │   ├── Fill
│   │   ├── Contain
│   │   └── Original
│   ├── Darkness overlay
│   ├── Horizontal position
│   ├── Vertical position
│   ├── Blur
│   └── Save personal appearance
│
├── Chat background
│   ├── Choose photo
│   ├── Preview
│   └── Remove
│
└── Locked photo themes
    └── Plans
```

Flutter should call this **app appearance**, not "website background".

---

# 15. PLANS & BILLING

## 15.1 Plans [P/U]

Current release can keep subscriptions disabled.

```text
Plans
│
├── Free plan
│   └── Current/included
│
├── Plus / Together
│   ├── Subscriptions disabled
│   │   └── Disabled / coming later
│   └── When enabled
│       └── "Choose plan"
│           └── → Checkout
│
└── Trial banner
    └── Shows trial expiry/remaining access
```

---

## 15.2 Checkout [P, dormant until enabled]

```text
Checkout
│
├── First name
├── Last name
├── Email
├── Phone
├── Address
├── City
├── Country
│
├── Cancel → Plans
└── Continue / Pay
    ├── Invalid fields → Inline errors
    ├── Test mode → Test Payment
    ├── PayHere → External secure checkout
    └── Disabled → Payment unavailable
```

No WhileAway email/phone OTP verification is required unless future payment provider requirements change.

---

## 15.3 Payment States [P/U]

```text
Payment
│
├── Success
│   └── → Plan Active
├── Failed
│   ├── Retry
│   └── Back to Plans
├── Cancelled
│   └── Plans
└── Awaiting server confirmation
    └── Poll / refresh state
```

---

# 16. SETTINGS HUB

## 16.1 Settings

```text
Settings
│
├── Account
│   └── → Account Settings
├── Partner & Shared Space
│   └── → Partner & Shared Space
├── Privacy & Security
│   └── → Security Hub
├── Notifications
│   └── → Notification Preferences
├── Appearance
│   └── → Appearance
├── Plan & Billing
│   └── → Plans
├── Data & Export
│   └── → Data & Export
├── Active Sessions
│   └── → Devices & Sessions
├── Help & About [U]
│   └── → Help
└── Sign Out
    └── ↳ Sign Out Confirmation
```

---

# 17. ACCOUNT SETTINGS

## 17.1 Account

```text
Account Settings
│
├── My profile → Profile
├── Change password → Change Password
├── Recovery code → Recovery Code Management
├── App lock → App Lock Settings
└── Delete account → Account Deletion Flow
```

---

## 17.2 Change Password [P]

```text
Change Password
│
├── Current password
├── New password
├── Show/hide password
│
└── Update password
    ├── Wrong current password → Error
    ├── Weak password → Validation
    └── Success
        ├── Other sessions revoked
        └── Success state
```

---

## 17.3 Recovery Code Management [P]

```text
Recovery Code
│
├── Has active recovery code
│   └── Replace code
│       ├── Current password
│       └── Generate → New Recovery Code
│
├── No recovery code
│   └── Create code
│       ├── Current password
│       └── Generate → New Recovery Code
│
└── New Recovery Code
    ├── Copy
    └── I saved it
```

---

# 18. SECURITY

## 18.1 Security Hub [U]

```text
Security
│
├── Change Password
├── Recovery Code
├── App Lock
├── Devices & Sessions
├── Privacy Controls
└── Security activity [U]
```

---

## 18.2 App Lock Settings [U]

```text
App Lock
│
├── Enable biometric
│   ├── OS supports → Authenticate → Enabled
│   └── Unsupported → Explanation
│
├── Enable PIN
│   └── Create PIN → Confirm PIN → Enabled
│
├── Auto-lock timing
│   ├── Immediately
│   ├── 1 minute
│   ├── 5 minutes
│   └── 15 minutes
│
└── Disable lock
    └── Authenticate → Disabled
```

---

## 18.3 Devices & Sessions [U]

```text
Devices & Sessions
│
├── Current device
│   └── Shows "This device"
│
├── Other session
│   └── Tap → Session Detail
│       └── "Sign out this device"
│           └── Confirm → Revoke
│
└── "Sign out all other devices"
    └── Confirm → Revoke all except current
```

---

# 19. NOTIFICATION PREFERENCES

## 19.1 Notifications Settings [P/U]

```text
Notification Preferences
│
├── Push notifications master toggle
│   ├── Enable
│   │   └── OS permission request
│   │       ├── Allow → Register device
│   │       └── Deny → Permission denied state
│   └── Disable → Unregister/mute device
│
├── Chat messages
├── Pings
├── Calls
├── Time Capsules
├── Partner activity
├── Hide message preview on lock screen [U]
└── Sound/vibration preferences [U]
```

If OS permission is permanently denied:

```text
Open device settings
    └── Native system settings
```

---

# 20. DATA & EXPORT

## 20.1 Data & Export [P/U]

```text
Data & Export
│
├── Beautiful PDF Memory Book [P]
│   └── Generate
│       ├── Loading
│       └── Native share/save sheet
│
├── JSON Backup [P]
│   └── Generate
│       └── Native share/save
│
├── Storage usage [U]
│   └── → Storage Breakdown
│
└── Delete/archive actions
    └── → Account Lifecycle
```

---

# 21. ACCOUNT / SPACE LIFECYCLE [U]

## 21.1 Disconnect Partner / Leave Space

Rules depend on owner/member role and shared-content policy.

```text
Disconnect / Leave
│
├── Explanation of what happens to:
│   ├── memories
│   ├── messages
│   ├── media
│   ├── partner access
│   └── account
│
├── Export first
│   └── → Data & Export
│
├── Cancel
└── Continue
    └── Re-authenticate
        └── Final confirmation
            └── Action performed
```

---

## 21.2 Archive Shared Space

```text
Archive Space
│
├── Explanation
├── Export first
├── Cancel
└── Archive
    └── Confirm → Archived Space State
```

---

## 21.3 Delete Account

```text
Delete Account
│
├── Warning
├── What happens to shared content
├── Download data first
├── Enter password / re-authenticate
│
└── Request deletion
    ├── Optional cancellation window [U]
    └── → Deletion Scheduled State
```

---

## 21.4 Delete Shared Space

Owner/permission-controlled.

```text
Delete Shared Space
│
├── Strong warning
├── Export option
├── Type confirmation / re-authenticate
└── Delete
    └── → Space Deleted / Signed Out
```

---

# 22. HELP & ABOUT [U]

```text
Help & About
│
├── How WhileAway works
├── Privacy
├── Terms
├── App version
├── Report a problem
├── Contact/support route
└── Open-source/licenses if applicable
```

---

# 23. GLOBAL PERMISSION FLOWS

## 23.1 Camera Permission

```text
Feature requests camera
│
├── First request
│   └── WhileAway explanation → OS permission
│       ├── Allow → Feature continues
│       └── Deny → Permission Denied State
│
└── Permanently denied
    └── "Open Settings" → Native settings
```

Used by:
- Profile photo
- Chat camera
- Video call

---

## 23.2 Microphone Permission

Used by:
- Voice note
- Audio call
- Video call

```text
Microphone permission
├── Allow → Continue
├── Deny → Explanation
└── Permanently denied → Open Settings
```

---

## 23.3 Photo Library Permission

Used by:
- Memory media
- Chat attachments
- Profile photo
- Appearance background

---

## 23.4 Notifications Permission

Used by:
- Chat push
- Ping
- Call
- Time Capsule

---

# 24. GLOBAL SYSTEM STATES

Every major page must define these where applicable.

## 24.1 Loading

```text
Open screen
└── Skeleton placeholders
    ├── Success → Real content
    └── Failure → Error state
```

## 24.2 Empty

Examples:
- No memories
- No messages
- No notifications
- No partner
- No search results
- No active Together media

Every empty state gets one obvious CTA.

## 24.3 Offline

```text
Offline
│
├── Persistent small offline indicator
├── Retry
└── Safe cached content remains visible when possible
```

Do NOT sign user out just because the internet is unavailable.

## 24.4 Server Error

```text
Something went wrong
├── Retry
└── Back
```

Never expose raw SQL/stack/`Failed to fetch`.

## 24.5 Upload Failure

```text
Upload failed
├── Retry
├── Remove attachment
└── Keep draft/message safe locally where appropriate
```

## 24.6 Session Expired

```text
Confirmed 401 SESSION_EXPIRED
└── Clear secure token
    └── → Sign In
        └── Optional message "Your session expired"
```

---

# 25. DEEP LINKS & PUSH TAP RESPONSES

## 25.1 Chat Push

```text
Tap chat notification
├── App locked → Unlock
└── → Chat
    └── Scroll to relevant message when possible
```

## 25.2 Ping Push

```text
Tap Ping
├── Unlock if needed
└── → Notification/Ping Detail
```

## 25.3 Incoming Call Push

```text
Tap/answer notification
└── → Incoming Call / Active Call
```

## 25.4 Time Capsule Ready

```text
Tap notification
└── → Capsule Ready / Reveal
```

## 25.5 Partner Invite Link

```text
Tap invite URL
├── Already signed in to another space
│   └── Safe conflict explanation
└── Signed out
    └── → Invite Preview / Join
```

---

# 26. BACK-BUTTON RULES

Flutter/Android system back and iOS gestures must behave consistently.

```text
Full screen detail
└── Back → Parent list

Bottom sheet
└── Back → Close sheet

Dialog
└── Back → Close only if safe

Composer with unsaved changes
└── Back → Save Draft / Discard / Continue

Active Call
└── Back → Minimize call, do NOT silently end

Together Room
└── Back → Return to app with mini-player if media continues

Payment external flow
└── Back → Payment pending/cancelled state, never assume success
```

---

# 27. PRIMARY NAVIGATION OWNERSHIP

To prevent duplicate/confusing navigation, each feature has one canonical home.

```text
HOME
├── status
├── streak
├── latest memory
├── relationship snapshot
└── quick actions

MEMORIES
├── timeline
├── gallery
├── search/filter
├── memory detail
├── drafts
└── time capsules

CREATE
└── all memory creation types

CHAT
├── private messaging
├── attachments
├── voice notes
├── message search
└── call shortcuts

US
├── partner/profile
├── relationship/shared space
├── Together Room
├── Pings/notifications
├── appearance
├── plans
├── settings
├── security
└── data/account
```

---

# 28. COMPLETE TOP-LEVEL SCREEN INVENTORY

## Launch / Auth
1. Splash / Launch Router
2. Offline Startup
3. App Unlock
4. Welcome
5. Sign In
6. Create Account
7. Recovery Code
8. First-Time Space Setup
9. Invite Partner
10. Join Invite
11. Invite Preview
12. Invalid Invite
13. Expired Invite
14. Space Full
15. Recovery Reset
16. New Recovery Code

## Main
17. Home
18. Memories
19. Memory Search
20. Memory Filter Sheet
21. Create Type Sheet
22. Memory Composer
23. Drafts
24. Memory Detail
25. Locked Capsule
26. Capsule Ready
27. Capsule Reveal
28. Media Viewer
29. Chat
30. Message Actions Sheet
31. Attachment Sheet
32. Attachment Preview
33. Voice Recording
34. Voice Preview
35. Chat Search
36. Send Ping Sheet
37. Notifications
38. Together Entry
39. Together Locked
40. Provider Picker
41. Load Shared Media
42. Active Together Room
43. Together Reconnecting
44. Outgoing Call
45. Incoming Call
46. Audio Call
47. Video Call
48. Love Studio
49. Call Ended
50. Us Hub

## Profile / Us
51. My Profile
52. Photo Source Sheet
53. Photo Crop Editor
54. Partner Detail
55. Relationship Details
56. Partner & Shared Space
57. Appearance
58. Plans
59. Checkout
60. Payment Success
61. Payment Failed/Pending
62. Settings Hub
63. Account Settings
64. Change Password
65. Recovery Code Management
66. Security Hub
67. App Lock Settings
68. Devices & Sessions
69. Session Detail
70. Notification Preferences
71. Data & Export
72. Storage Breakdown
73. Disconnect / Leave Flow
74. Archive Space
75. Delete Account
76. Deletion Scheduled
77. Delete Shared Space
78. Help & About

## Global/system
79. Camera Permission
80. Microphone Permission
81. Photo Permission
82. Notification Permission
83. Generic Loading/Skeleton
84. Generic Empty State
85. Offline/Reconnecting
86. Server Error
87. Upload Failure
88. Session Expired
89. Confirmation Dialog System
90. Toast/Snackbar System
91. Native Share Sheet handoff
92. Mini Together Player
93. Mini Active Call State
```

This inventory represents **93 distinct screens/sheets/system states**, while many share reusable components and therefore do not require 93 completely different Flutter page files.

---

# 29. FEATURE-PRESERVATION TAP RULE

For every interactive element implemented in Flutter:

```text
TAP
 ↓
UI intent
 ↓
Provider/ViewModel action
 ↓
Repository/API call
 ↓
Backend business rule
 ↓
Success/Error result
 ↓
Deterministic UI response
```

Example:

```text
Memory Detail
  └── Tap Delete
       ↓
Confirm Dialog
       ↓
User confirms
       ↓
MemoryController/ViewModel
       ↓
DELETE /api/v1/memories/{id}
       ↓
Backend checks author/space permission
       ↓
Delete
       ↓
Success
       ↓
Return to Memories + snackbar
```

No button should exist without a defined response.

No backend function should exist without a reachable UI flow unless it is intentionally system/internal.

---

# 30. FRONTEND HANDOFF RULE

The Flutter/frontend developer should receive this hierarchy together with:

```text
1. Feature Preservation Matrix
2. API Contract
3. Auth Design
4. Database Schema
5. Backend integration documentation
6. Stitch/Figma UI references
```

For every screen they implement, they should mark:

```text
[ ] UI complete
[ ] All meaningful taps wired
[ ] Loading state
[ ] Empty state
[ ] Error state
[ ] Offline state where relevant
[ ] Permission state where relevant
[ ] API connected
[ ] Existing feature parity passed
[ ] Android tested
[ ] iOS behavior checked
```

---

# FINAL MOBILE FLOW

```text
                 ┌──────────────┐
                 │    Splash    │
                 └──────┬───────┘
                        │
              ┌─────────┴─────────┐
              │                   │
           Signed out          Signed in
              │                   │
              ▼                   ▼
          Auth Flow           App Unlock
              │                   │
              └──────────┬────────┘
                         ▼
                      HOME
                         │
       ┌─────────────────┼──────────────────┐
       │                 │                  │
       ▼                 ▼                  ▼
   MEMORIES           + CREATE            CHAT
       │                                    │
       │                                    ├── Ping
       │                                    ├── Audio Call
       │                                    └── Video Call
       │
       └─────────────────┬──────────────────┘
                         │
                         ▼
                        US
                         │
          ┌──────────────┼──────────────┐
          │              │              │
       Profile        Together       Settings
          │              │              │
          │           Calls/Media       ├── Security
          │                             ├── Notifications
          ├── Partner                   ├── Appearance
          ├── Relationship              ├── Data
          └── Shared Space              └── Account lifecycle
```

## Locked UX Principle

The Flutter app should expose only **five primary destinations**, while preserving every existing advanced feature behind logical secondary flows.

**Simple surface. Full power underneath.**
