<p align="center">
  <img src="Design/AppIcon.svg" width="120" alt="Locus icon">
</p>

<h1 align="center">Locus for iOS</h1>

<p align="center">Set your iPhone's GPS location from the iPhone itself. No computer, no jailbreak.</p>

Locus picks a point on the map and makes the whole system (Maps, every app) believe the iPhone is there. It talks to the iPhone's own developer location service through a loopback VPN, using the [idevice](https://github.com/jkcoxson/idevice) library.

> [!IMPORTANT]
> Built for personal and educational use. Many apps and games forbid location spoofing in their terms. You are responsible for how you use it.

## Quick path

```bash
./scripts/build-idevice.sh   # builds idevice once (Rust, ~10 min)
cp Config/Signing.example.xcconfig Config/Signing.xcconfig   # your team and bundle ID
xcodegen generate            # creates Locus.xcodeproj
open Locus.xcodeproj         # Run on your iPhone
```

Then, on the iPhone: open Locus › gear › **Pair**, and confirm the code in **Settings › Privacy & Security › Developer Mode**.

## Requirements

| What | Version / note |
|------|----------------|
| Mac with Xcode | Xcode 27, Swift 6 |
| [Rust](https://rustup.rs) via rustup | builds idevice for iOS, simulator and macOS |
| [XcodeGen](https://github.com/yonaskolb/XcodeGen) | `brew install xcodegen` |
| iPhone | **Developer Mode** on. Built and tested on iOS 27.2; earlier versions are untested |
| LocalDevVPN (App Store) | routes `10.7.0.1` back to the iPhone |
| Apple ID | a free account works; apps signed this way expire after 7 days |

## Setup

1. **Build idevice.** `./scripts/build-idevice.sh` clones idevice at a pinned commit and builds `Vendor/IdeviceFFI.xcframework`. It is not committed because of its size.
2. **Generate the project.** `xcodegen generate`. The Xcode project is generated from `project.yml` and is not committed.
3. **Sign.** Copy `Config/Signing.example.xcconfig` to `Config/Signing.xcconfig` and fill in your team ID and bundle identifier. That file is ignored by git.
4. **Run** the `Locus` scheme on your iPhone.
5. **Pair once.** With Wi-Fi and LocalDevVPN connected, open the gear › **Pair**. Go to Settings › Privacy & Security › Developer Mode, tap **Pair with Locus-XXXX** and type the code Locus shows.

## Using it

| Action | Result |
|--------|--------|
| Tap the map, search a place, or type coordinates (`#`) | Chooses a destination |
| **Set Location** | The iPhone reports that point system-wide |
| **Back to Real Location** | Stops the simulation; the camera follows your real position |

Keep Locus open or in the background while simulating. **Swiping it away ends the simulation**, because the connection to the iPhone lives inside the app.

## How it works

```
Locus ──TCP──▶ 10.7.0.1 (LocalDevVPN loops back) ──▶ iPhone RemotePairing tunnel
                                                      └─▶ DVT location simulation
```

- **Pairing:** Locus advertises itself over Bonjour as a pairable host. Settings shows it under Developer Mode, and the resulting pairing record is stored in the app's Application Support folder.
- **Staying alive:** while a location is set, a silent audio loop and background location updates keep the app running. The location is re-sent every 20 seconds so the tunnel does not go idle.

## Architecture

Hexagonal, with CQRS in the application layer. Dependencies point inwards.

| Layer | Folder | Contains |
|-------|--------|----------|
| Domain | `Sources/Domain` | Value objects (`Coordinates`, `Place`), ports (`LocationController`, `DevicePairer`, `PlaceSearcher`) and errors |
| Application | `Sources/Application` | Use cases: `SetLocation`, `ClearLocation`, `PairDevice` commands; `SearchPlace`, `CheckPairing` queries |
| Infrastructure | `Sources/Infrastructure` | Adapters: idevice (device), MapKit (search), background keep-alive, fakes for tests |
| Presentation | `Sources/Presentation` | View models, UI-framework free |
| App | `App/` | SwiftUI views and the composition root (`App/Container`) |

## Testing

```bash
swift test
```

Domain, application, infrastructure and presentation are covered with Swift Testing. The device adapters need a real iPhone and are tested by hand.

## Known limitations

- After **Back to Real Location**, iOS can take a while to find you again, especially indoors. Apple's own `devicectl` behaves the same.
- Some apps detect simulated locations.
- With a free Apple ID, reinstall every 7 days.

## Acknowledgements

- [idevice](https://github.com/jkcoxson/idevice) by Jackson Coxson (MIT). Its license is shown in the app's Setup screen.
- [GeoHop](https://github.com/demonking12212/GeoHop), the on-device reference this app was rebuilt from.
- [Comfortaa](https://fonts.google.com/specimen/Comfortaa) by Johan Aakerlund (SIL Open Font License).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Report security issues as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
