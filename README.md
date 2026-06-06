# Calara iOS SDK

Two lines to attribute App Store sales to the creators that drove them.

```swift
import Calara

@main
struct MyApp: App {
    init() {
        Calara.configure(apiKey: "calara_live_…")
    }
    var body: some Scene { /* … */ }
}
```

That's it. No App Store Connect key, no `.p8` upload, no per-event tracking calls.

## What it does

1. **First launch.** Posts a tiny device fingerprint (locale, timezone, OS major + device) to `/v1/attribution/launch`. The server matches against recent clicks on `calara.app/c/<creator_tag>` links and returns an `attribution_token` the SDK persists.
2. **Every StoreKit 2 transaction.** Forwards Apple's signed JWS to `/v1/transaction`. Calara verifies the JWS server-side against the pinned Apple Root CA - G3 — your private signing material never leaves your account.
3. **Retries.** Transient network failures retry with 0s/2s/8s backoff in-process, then persist to `UserDefaults` for the next launch.

## What it does NOT do

- Read or modify any of your IAP business logic — you still call `transaction.finish()` on your own schedule.
- Collect user identifiers, IDFA, or any PII.
- Make synchronous calls during `Calara.configure`. Everything happens in a detached `Task`.

## Requirements

- iOS 15+ (StoreKit 2)
- Swift 5.9+

## Installation

Swift Package Manager:

```
.package(url: "https://github.com/CalaraApp/calara-swift", from: "0.1.0")
```

## Configuration

| Argument | Required | Default |
|---|---|---|
| `apiKey` | yes | — |
| `baseURL` | no | `https://calara.app` |

The `apiKey` is shown exactly once in your Calara dashboard — store it as a Swift constant or pull it from your build config.

## Idempotency

`Calara.configure(apiKey:)` is safe to call multiple times. Only the first call takes effect.

Replays from `Transaction.updates` are deduplicated automatically.
