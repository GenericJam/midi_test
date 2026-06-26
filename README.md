# MidiTest

A small [Mob](https://github.com/GenericJam/mob) demo that turns a phone into a
**Bluetooth MIDI device**. Tap the on-screen keyboard and the notes play into a
computer (or any BLE-MIDI host) over Bluetooth LE; MIDI the computer sends back
is decoded and shown on screen. Same Elixir, same UI, on **iOS and Android** —
the whole app runs on the BEAM inside the native shell.

![MidiTest keyboard screen](screenshot.png)

## What it demonstrates

- **BLE-MIDI out** — the phone advertises itself as a standard BLE-MIDI
  peripheral (it shows up in macOS Audio MIDI Setup → Bluetooth, or any BLE-MIDI
  client). Tapping a key sends a Note On/Off.
- **BLE-MIDI in** — when the connected computer writes MIDI back, the phone
  decodes it and shows the latest event ("from computer: on 60 v100").
- **Cross-platform from one codebase** — the screen and MIDI logic are plain
  Elixir; only the Bluetooth radio bridge is per-platform native.

Both directions are device-verified on a Moto G power (Android 11) and an
iPhone SE (3rd gen): a Mac connects as the central and exchanges live MIDI in
both directions.

## How it works

The app itself is tiny — the work lives in two plugins it pulls in:

| Layer | Package | Role |
|---|---|---|
| App | this repo | a Mob app whose home lists the plugin's demo screens |
| MIDI transport | [`mob_midi`](https://github.com/GenericJam/mob_midi) | `MobMidi.Ble` — BLE-MIDI packet framing + the keyboard screen |
| Bluetooth | [`mob_bluetooth`](https://github.com/GenericJam/mob_bluetooth) `~> 0.3` | `MobBluetooth.Le` — the generic BLE GATT **peripheral** primitive (advertise a service, notify subscribers, receive writes) |
| Runtime | [`mob`](https://github.com/GenericJam/mob) | BEAM-on-device framework (SwiftUI on iOS, native views on Android) |

The keyboard screen advertises the Bluetooth-SIG BLE-MIDI service via
`MobBluetooth.Le`, encodes key taps as BLE-MIDI packets and `notify`s subscribed
centrals, and decodes incoming writes with `MobMidi.Ble.decode_packet/1`. The
only MIDI-specific code is the two BLE-MIDI UUIDs and the 13-bit-millisecond
timestamp framing; the advertising, GATT server, and notifications are generic
Bluetooth.

## Requirements

- Elixir 1.18+ and the Mob toolchain (see [mob](https://github.com/GenericJam/mob))
- **Android:** Android SDK + JDK 17
- **iOS:** Xcode, a physical device (BLE needs a real radio — the Simulator has none), and a signing identity

## Build and run

```bash
mix deps.get
mix mob.install        # downloads the on-device OTP runtimes

# deploy + launch on a connected device
mix mob.deploy --android
mix mob.deploy --ios
```

`mob.exs` (the per-machine build config: toolchain paths + signing) is
**git-ignored** — create your own following the Mob setup docs.

## Trying the MIDI link

1. Open the **MIDI Keyboard** screen on the phone — it starts advertising as
   "Mob MIDI".
2. On a Mac: **Audio MIDI Setup → Window → Show MIDI Studio → Bluetooth**, find
   "Mob MIDI", click **Connect**. (Note: BLE-MIDI devices only appear here, not
   in System Settings → Bluetooth.)
3. Tap keys → Note On/Off arrive in any MIDI app or DAW. Send MIDI back from the
   Mac and watch the "from computer:" line update.

## Status

BLE-MIDI works both directions on both platforms. **USB-MIDI** (wired
controllers) and **network / RTP-MIDI** are separate transports in `mob_midi`
that aren't wired into this demo yet.

## License

MIT — see [LICENSE](LICENSE).
