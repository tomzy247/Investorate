# METRICS

Nairametrics reader app for MVP 1. Phase 1 covers accounts, News and Podcasts. Phase 2 adds the Videos tab. Phase 3 adds the Forum tab. Data is mocked behind repository interfaces so live APIs can replace the mock layer later.

## Run

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter analyze
flutter test
```

## Current scope

- Guest reading and mock email / Google / Apple sign-in
- News Top 10, article view, saved stories, reactions, and share
- Videos: vertical feed, muted autoplay, captions, like/save/share, related story, data saver
- Podcasts, full player, and a mini-player that stays available across tabs
- Forum: For you / Following feeds, threads, composer, profiles, likes, reposts, quotes, follows, report/block, ticker tags, guidelines, and Discuss in Forum on articles
- Light / dark theme, text size, snap mode, and category preferences

Live auth, push notifications, search, offline downloads, and the back office are out of this slice.
