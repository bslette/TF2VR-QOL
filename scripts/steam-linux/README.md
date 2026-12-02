# Steam Linux (Proton) Launch Wrapper

Helper scripts for launching **Titanfall 2 VR** (`Titanfall2VRLauncher.exe`) through Steam + Proton on Linux.

## What this solves

1. **Proton `[*] Starting Origin` hang:** Northstar's launcher can hang in `WaitForInputIdle` when starting EA App (`EADesktop.exe`) directly under Wine/Proton. `launch_vr.bat` starts EA App separately, waits for it to finish signing in, and launches `Titanfall2VRLauncher.exe` with `-noOriginStartup`.
2. **Steam `steam2ea://` target:** `launch_tf2vr.sh` rewrites `%command%` to run `launch_vr.bat` inside the game's Proton/Steam Linux Runtime environment with `TF2VR_OPENXR=1`.

## Prerequisites

- **Titanfall 2** launched at least once in Steam so the Proton prefix and EA App are initialized.
- **Current Microsoft VC++ 2015–2022 x64 Redistributable (`vc_redist.x64.exe`)** installed in the Titanfall 2 Proton prefix (`compatdata/1237970/pfx`). Older `msvcp140.dll` builds (pre-14.40) crash `Titanfall2VR.dll` at `MSVCP140.dll` (`std::mutex` ABI mismatch).
- **Northstar + Titanfall 2 VR** installed in the Titanfall 2 directory (`Titanfall2VRLauncher.exe` and `TF2VR/`), plus `TF2VR-QOL` built and installed into `TF2VR/packages/`:
  ```bash
  ./scripts/build-linux.sh --install "/path/to/Titanfall2/TF2VR/packages"
  ```

## Usage

In **Steam → Titanfall 2 → Properties → General → Launch Options**, set:

```bash
/path/to/TF2VR-QOL/scripts/steam-linux/launch_tf2vr.sh %command%
```

Start your VR runtime (SteamVR / WiVRn) first, then click **Play** on Titanfall 2.

### Optional environment variables

- `TF2_DIR`: Override auto-detection of the `Titanfall2` install directory (auto-detected from `STEAM_COMPAT_INSTALL_PATH` or Steam's `libraryfolders.vdf`).
- `TF2VR_EA_WAIT`: Seconds to wait for EA App to initialize before launching the game (default: `25`).
