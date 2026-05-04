# HOME Mx

A native iOS app for a home maintenance membership business. Three distinct user experiences — guest prospects, active members, and field technicians — in a single SwiftUI application.

## Architecture

```
HomeMXApp (entry point)
├── Guest Flow       — Sales funnel: quiz assessment → scoring → booking
├── Member Views     — Dashboard: home, service history, profile, service requests
└── Tech Views       — Operations: daily queue, checklists, time tracking, GPS
```

### Role-Based Routing

The app authenticates two ways:
- **Members** — Magic link (passwordless email)
- **Technicians** — Email/password (works offline)

Role is determined at login and drives which tab bar the user sees.

## Tech Stack

- **Swift 6.0 / SwiftUI** — iOS 17.0+
- **Supabase** — Postgres, Auth (magic links), Storage, Realtime, Edge Functions
- **CoreLocation** — Geofencing for automatic on-site detection
- **PhotosUI** — Before/after photo capture during service visits
- **Security.framework** — Keychain credential storage

## Features

### Guest Experience
- Home assessment quiz (14 questions across 5 categories)
- Automated scoring algorithm determines maintenance needs
- Direct booking flow for free home assessment visit

### Member Dashboard
- Upcoming and past service visit history
- Service request submission with photo upload
- Membership tier display and profile management
- Direct contact with support team

### Technician Operations
- Daily job queue with route optimization hints
- Per-visit checklists (customizable per service type)
- GPS-verified clock-in/clock-out with automatic geofence detection
- Before/after photo documentation per checklist item
- Time tracking with travel vs. on-site breakdown

## Design System

Premium "private members club" aesthetic:
- Navy/cream color palette with accent gradients
- Georgia serif typography for headings
- Minimalist navigation with large touch targets
- Consistent component library (buttons, cards, inputs)

## Project Structure

```
HomeMX/
├── HomeMXApp.swift              — App entry, role-based routing
├── DesignSystem.swift            — Colors, typography, spacing
├── Models/
│   └── Member.swift              — All data models (15+ structs/enums)
├── Services/
│   ├── APIClient.swift           — HTTP client with auth token injection
│   ├── AuthService.swift         — Magic link + password auth
│   ├── GeofenceService.swift     — Location tracking for techs
│   └── KeychainHelper.swift      — Secure credential storage
└── Views/
    ├── Components/HMLogo.swift   — Branded logo component
    ├── Guest/                    — Quiz + booking flow
    ├── Member/                   — 5 member views
    └── Tech/                     — 5 technician views
```

## Building

Requires Xcode 16+ and iOS 17.0+ deployment target. Uses XcodeGen for project generation:

```bash
xcodegen generate
open HomeMX.xcodeproj
```

## License

MIT
