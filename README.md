# Voice Dictation for Mac

A simple, free and customisable way to do voice transcription on your Mac, based on Whisper.

**Minimum requirement:** a Mac with Apple Silicon (M1 or later).

Hold a key, speak, let go. Your words are transcribed on your Mac and pasted where you are typing. The key is **Right Option** by default, and you can [choose another](#change-the-trigger-key).

- Runs locally: no cloud service and no subscription
- Detects the spoken language (used with English and Hebrew)
- Cleans up English: filler words, stuttering, self-corrections and lists

## How it works

Whisper stays loaded in a server and does both jobs in one pass. English then goes to a small local model for cleanup.

![How it works: hold the trigger key and speak, Whisper transcribes, English is cleaned up by Ollama, and the text is pasted](docs/how-it-works.svg)

## The pieces

### Hammerspoon and Lua

[Hammerspoon](https://www.hammerspoon.org) is a free Mac app that lets you automate your Mac with small scripts: react to keys, run programs, show messages on screen.

Those scripts are written in Lua. Ours is `hammerspoon/init.lua`. It watches the trigger key, records while you hold it, shows *Recording...* and *Transcribing...*, runs `dictate.sh` and presses Cmd+V.

### Whisper

[whisper.cpp](https://github.com/ggml-org/whisper.cpp) turns speech into text, using the `large-v3-turbo` model. It runs as a background server, so the model stays loaded between dictations. It also reports which language you spoke.

### Ollama

[Ollama](https://ollama.com) runs language models on your own Mac. It listens on `localhost:11434`, and `dictate.sh` sends it your transcript to tidy up.

### Qwen, the cleanup model

The model is `qwen2.5:3b`: small and quick. It cleans up English reasonably well, but **it did not manage Hebrew well**. In our tests it sometimes translated it or mixed in other languages, so Hebrew is pasted exactly as Whisper wrote it.

A stronger multilingual model may be able to clean up Hebrew just like English. We have not tested one. To try:

1. Download a model with `ollama pull <model>`.
2. In `dictate.sh`, set `CLEANUP_MODEL` to its name.
3. Set `CLEANUP_LANGS=(en he)`.
4. Add a Hebrew example or two, and test before relying on it.

A larger model will likely be slower and use more memory. If it takes longer than `CLEANUP_TIMEOUT`, the uncleaned text is pasted.

### dictate.sh

The script that ties it together. From top to bottom:

| Part | What it does |
|---|---|
| Settings | Where Whisper is, which model cleans up, which languages, how long to wait |
| `CLEANUP_PROMPT` | The instructions for the model |
| `cleanup()` | Sends the instructions, examples and your words to Ollama, then checks the reply |
| Pass 1 | Transcribes and detects the language, using the server, or `whisper-cli` if it is not running |
| Pass 2 | Decides whether to clean up |
| Finish | Copies the text to the clipboard |

The recording is deleted when the script ends.

## Make it yours

### Change the trigger key

Edit the two `TRIGGER_` lines at the top of `~/.hammerspoon/init.lua`, then choose **Reload Config**. Any of the keys listed in the comment there works. They are all modifier keys; an ordinary key such as F5 would need a small code change.

### Change how text is cleaned up

`~/.local/bin/dictate.sh` holds everything the model is told:

- **Instructions:** `CLEANUP_PROMPT`, a list of rules in plain English. Add, remove or reword them. Don't use apostrophes.
- **Examples:** the `user` and `assistant` pairs in `cleanup()`. Each shows what you might say and what should be pasted. Adding a pair is often the most effective way to teach the model your style.
- **Stuttering:** the parts marked `STUTTERING`.

No reload is needed; changes apply to your next dictation.

## Install

Needs a Mac with Apple Silicon (M1 or later: MacBook, Mac mini, iMac or Mac Studio) and [Homebrew](https://brew.sh). Allow about 4 GB for the models.

```zsh
git clone https://github.com/haydenmarchant/voice-dictation.git
cd voice-dictation
./install.sh
```

Then, in **System Settings > Privacy & Security**, allow Hammerspoon under **Accessibility** and **Microphone**, and choose **Reload Config** from the Hammerspoon menu bar icon.

## Settings

Near the top of `~/.local/bin/dictate.sh`:

| Setting | Meaning |
|---|---|
| `CLEANUP_MODEL` | Ollama model used for cleanup |
| `CLEANUP_LANGS` | Languages to clean up; `()` turns cleanup off |
| `CLEANUP_TIMEOUT` | Seconds before pasting the uncleaned text |
| `CLEANUP_PROMPT` | The cleanup rules. Don't use apostrophes in it |

## Good to know

- The Whisper server keeps about 1.9 GB of memory in use.
- The cleanup model is small and can change wording. Check names, numbers and dates.
- Hebrew is pasted as transcribed. Short phrases are sometimes detected as English.
- Text with Hebrew letters skips cleanup.
- If the wrong microphone records, change `:0` in `~/.hammerspoon/init.lua`. List devices with `ffmpeg -f avfoundation -list_devices true -i ""`.
- Dictated text stays on your clipboard after pasting.

## Uninstall

```zsh
launchctl bootout gui/$(id -u)/local.whisper-server
rm ~/Library/LaunchAgents/local.whisper-server.plist ~/.local/bin/dictate.sh
```

Then remove the dictation code from `~/.hammerspoon/init.lua`.
