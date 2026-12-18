# KiriGram for Ubuntu Touch

A Telegram client for Ubuntu Touch based on [UBports TELEports](https://gitlab.com/ubports/development/apps/teleports). The ARM64 build runs on the Moto G7 Power (ocean) with Ubuntu Touch 24.04.

Forum groups open on their topic list. The client supports personal chats, groups and secret chats. It excludes private bot conversations and broadcast channels. Bots can still participate in groups.

## Build and test

Follow [the build guide](TOPICS.md) to prepare Clickable, Podman and the ARM64 dependencies. From a prepared checkout, run the following command for a test build with public sample credentials.

```sh
./build-kousaka
```

For a personal build, follow the [local credential instructions](TOPICS.md#local-credentials-and-build). Keep credentials and personal Click packages private.

The launcher displays **TELEports Kousaka Test**. Its Click ID is `sis.kousaka.teleports`, so it can coexist with the OpenStore version. See [feature coverage and test results](PARITY.md) for verified behavior and outstanding checks.

## Repository layout

- `main` contains KiriGram development.
- `upstream` preserves the [imported TELEports baseline](https://github.com/airi-kozume/KiriGram_UBTouch/commit/431b701c478dd707db295c3bebc4d2be8b781620).
- [Original upstream documentation](UPSTREAM.md), [changelog](CHANGELOG.md) and [license](LICENSE) remain available.
