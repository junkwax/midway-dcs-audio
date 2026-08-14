# DCS Prep — Audacity plugin for prepping audio for DCS encoding

A one-click [Audacity](https://www.audacityteam.org/) effect that cleans up a
sound clip so it encodes cleanly into the **DCS** audio format used by
Williams/Midway arcade games (e.g. *Mortal Kombat II / 3 / Ultimate MK3*) and
DCS pinball machines.

It handles the boring-but-important prep — DC removal, band-limiting, and
anti-click fades — so your clips don't come out **static, muffled, or too
quiet** after the lossy DCS compression squeezes them down.

> **File:** `dcs-prep.ny` · **Version:** 1.0.5 ·
> **Works with:** Audacity 3.x (built/tested on 3.7) · **License:** public domain

---

## Why you need this

DCS is a **lossy, mono, 16-bit, 31250 Hz** codec running on a tiny arcade sound
board. Feeding it raw clips tends to go wrong in predictable ways:

| Problem | Cause | What DCS Prep does |
|---|---|---|
| Clip sounds **static / swirly** | Re-encoding through MP3 (a 2nd lossy pass) before DCS | Reminds you to export **WAV, not MP3** |
| Sharp sounds turn **muffled** | Signal driven too hot; the codec smears loud transients | Leaves loudness alone by default, and gives you an optional **cut** plus a headroom recipe (below) |
| Clip is **too quiet** in game | No normalization; buried under other sounds | Optional **boost**, plus a Normalize step in the workflow |
| **Clicks/pops** at start or end | Waveform starts/ends mid-cycle at high amplitude | Adds tiny **edge fades** |
| **Rumble / harshness** | Sub-bass and ultrasonics the speaker/codec can't use, wasting bits | Optional **high-pass / low-pass** |

---

## Requirements

- **Audacity 3.x** (any recent version; the Effect-menu Plugin Manager and
  Nyquist Plug-in Installer are used below).
- Your source clip open in Audacity.

No other dependencies — it's a plain Nyquist plugin.

---

## Installation

### Easiest (all platforms): the built-in installer

1. Download `dcs-prep.ny`.
2. In Audacity: **Tools → Nyquist Plug-in Installer…**
3. Select `dcs-prep.ny` and confirm. Audacity copies it to the right place and
   enables it automatically.
4. It now appears at the bottom of the **Effect** menu as **"DCS Prep…"**.

### Manual (drop the file in the Plug-Ins folder)

1. Copy `dcs-prep.ny` into your Audacity **Plug-Ins** folder:

   | OS | Folder |
   |---|---|
   | **Windows** | `%APPDATA%\audacity\Plug-Ins\` |
   | **macOS** | `~/Library/Application Support/audacity/Plug-Ins/` |
   | **Linux** | `~/.local/share/audacity/Plug-Ins/` |

   (On Windows you can also use the install folder under `Program Files`, but
   that needs admin rights.)

2. Restart Audacity (or rescan).
3. **Effect → Add / Remove Plug-ins…**, find **"DCS Prep…"**, select it, click
   **Enable**, then **OK**.

It stays in the Effect menu permanently after that.

---

## Usage

1. Open (or drop in) your clip. Select the audio you want to prep
   (**Ctrl/Cmd+A** selects all).
2. **Effect → DCS Prep…**
3. Choose your options (see below) and click **Apply**.
4. **Effect → Normalize…** to set loudness — see
   [Loudness](#loudness-run-normalize-after) below.
5. **File → Export → Export as WAV**, format **"WAV (Microsoft) signed 16-bit
   PCM."**

> ### The one rule: export **WAV**, never **MP3**.
> Your source MP3 is already one lossy generation. Re-exporting to MP3 stacks a
> second one, and DCS adds a third — that pile-up is what makes clips sound
> static/wonky. WAV is lossless; keep the chain to *(source) → DCS* only.

### Controls

| Control | Options | What it does |
|---|---|---|
| **Boost / cut (dB, optional)** | −24 … +24 dB, default **0** | Straight gain applied to the clip. Leave at 0 and use Normalize for loudness; reach for it when you want one clip to sit deliberately louder or quieter than the rest. |
| **Remove low rumble** | Yes / No (default **Yes**) | ~90 Hz high-pass. Strips sub-bass the arcade speaker can't reproduce and that just wastes codec bits. |
| **Roll off ultrasonics** | Yes / No (default **Yes**) | ~14 kHz low-pass. Content above the codec's range only aliases/harshes; trimming it lets the codec spend bits on what you actually hear. |
| **Anti-click edge fades** | Yes / No (default **Yes**) | 3 ms fade in/out to prevent clicks at the clip edges. Skipped automatically on clips shorter than 20 ms. |

Leave the three Yes/No toggles on **Yes** unless you have a specific reason not
to. DC offset is always removed.

### Loudness: run Normalize *after*

The plugin deliberately doesn't normalize — Audacity's own **Effect →
Normalize…** does it better, and keeping them separate lets you pick a target
per clip. Run it after DCS Prep, with **peak amplitude** set to:

| Sound type | Target | Why |
|---|---|---|
| **Voice / sustained** — laughs, announcer lines, shouts, wooshes, screams | **−1.5 dB** | Loud enough to cut through, still short of the codec's ugly zone. |
| **Loop / ambient** — spin loops, fire, hums | **−1.5 dB** | Same; these hold steady so there's no transient to protect. |
| **Transient / impact** — punches, kicks, hits, stabs | **−3 dB** | The extra headroom keeps sharp attacks crisp instead of muffled. |

**Don't normalize to 0 dB.** DCS distorts hot signals, and a slammed clip is
exactly what comes back sounding smeared.

---

## What one click actually does

In order:

1. **DC offset removal** (18 Hz high-pass) — prevents offset clicks.
2. **Rumble high-pass** (~90 Hz, optional).
3. **Ultrasonic low-pass** (~14 kHz, optional).
4. **Boost / cut** (optional, off at 0 dB).
5. **Edge fades** (3 ms in/out, optional).

Loudness is a separate Normalize pass — see above. The plugin keeps your track's
channel count and sample rate unchanged (see below).

---

## Mono & sample rate

DCS is **mono, 31250 Hz**. This plugin does **not** change your channel count or
sample rate — that's left to you or your encoder, because there's usually a
better place to do it:

- **To go mono:** **Tracks → Mix → Mix Stereo Down to Mono** before exporting.
- **Sample rate:** most DCS encoders resample your WAV automatically, so a
  44.1 kHz WAV is fine. If you want to match the hardware exactly, set the
  project rate to **31250 Hz** (bottom-left of the Audacity window) before
  exporting.

If your encoding workflow handles mono/resample for you, just export whatever
Audacity gives you and let it convert.

---

## Troubleshooting

- **"DCS Prep…" doesn't appear in the Effect menu** — make sure you enabled it
  in **Effect → Add / Remove Plug-ins…**, then restart Audacity.
- **Error about the signal / channels when you run it** — try converting the
  track to mono first (**Tracks → Mix → Mix Stereo Down to Mono**) and run it
  again. If it still fails, note your Audacity version.
- **Still sounds bad after encoding** — check you exported **WAV, not MP3**, and
  that you didn't run any *other* lossy step in between.

---

## Optional: true one-click "prep + export" (and batch)

Audacity **Macros** let you chain *DCS Prep* + *Normalize* + *Export* into a
single command you can even run on a whole folder of clips at once. Set it up
once:

1. **Tools → Macros…**
2. Click **New**, name it e.g. `DCS Prep + Export`.
3. With the macro selected, click **Insert** and add these commands in order:
   - **DCS Prep** *(leave Boost/cut at 0 and the toggles on Yes)*
   - **Normalize** *(peak amplitude −1.5 dB, or −3 dB for a batch of impacts)*
   - **Export as WAV**
4. Close the Macros dialog.

To use it:

- On the current project: **Tools → Apply Macro → DCS Prep + Export**.
- On a folder of files (batch): **Tools → Apply Macro → Apply Macro to
  Files…**, pick your clips, and Audacity writes prepped WAVs into a
  `macro-output` subfolder — no manual clicking per file.

> Because a macro runs non-interactively, it uses one fixed Normalize target for
> every file. If you mix voices and impacts, either make two macros (one per
> target) or just run the effect manually for the odd ones.

---

## Uninstall

Delete `dcs-prep.ny` from the Plug-Ins folder above (or disable it in
**Effect → Add / Remove Plug-ins…**), then restart Audacity.

---

## Credits

Built for the MK2-from-source / DCS audio modding workflow. Public domain — copy,
modify, and redistribute freely. See [LICENSE](LICENSE).
