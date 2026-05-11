# Lumi (ongoing project, not completed)

A local AI chatbot with an animated character, text chat via SillyTavern, and real-time talking animations — all running on your own hardware.

---

## Stack Overview

| Component | Role |
|---|---|
| **Local LLM** | Generates the character's responses (e.g. Ollama, KoboldCpp, LM Studio) |
| **SillyTavern** | Chat frontend and character card host |
| **SillyTavern Extension** | Bridges SillyTavern events to the Godot animation layer via WebSocket |
| **Godot** | Renders the animated character and plays animations in response to chat events |

---

## Architecture

```
User types in SillyTavern
        │
        ▼
  SillyTavern Extension
  (intercepts LLM reply events)
        │
        │  WebSocket (ws://localhost:9080)
        │  Sends comma-separated animation names
        │  e.g. "talk,smile"
        ▼
  Godot Animation Server
  (WebSocket server on port 9080)
        │
        ▼
  Animation queue plays sequentially:
  - 0.3s pause between queued animations
  - Auto-blink runs every 2-5s
```

---

## Project Structure

The character is built from stacked PNG layers, each as a separate `Sprite2D` node. Animations are created in Godot's `AnimationPlayer` and `AnimationPlayerBlink` by keyframing the visibility of each layer:

| Layer | File | Used in |
|---|---|---|
| Body | `base.png` | Always visible |
| Eyes closed | `eyes_closed.png` | `blink` animation |
| Mouth open | `mouth_open.png` | `talk` animation |
| Mouth smile | `mouth_smile.png` | `smile` animation |

---

## Setup

### 1. Local LLM
Set up your preferred local LLM backend and connect it to SillyTavern as usual (Ollama, KoboldCpp, LM Studio, etc.).

### 2. SillyTavern
Install SillyTavern and load your character card. Place the `Lumi script` folder inside `SillyTavern/public/scripts/extensions/third-party/`. Then add the following exact string to her character description: "Lumi rarely smiles; however, when she does, she ends her message with (smiles)."

### 3. Godot
- Download Godot and import project.godot which is inside the `Lumi model` folder.
- Run the scene — it starts a WebSocket server on **port 9080**.

---

## Animations

The Godot server receives a comma-separated list of animation names and plays them in order.

| Name | Description |
|---|---|
| `talk` | `mouth_open` layer toggled on |
| `smile` | `mouth_smile` layer shown |

Auto-blinking runs independently every 2-5 seconds.

---

## WebSocket Protocol

The extension connects to `ws://localhost:9080` and sends plain text messages.

**Message format:**
```
action1,action2
```

**Example:**
```
talk,smile
```

Animations are queued and played sequentially with a 0.3s gap between each.

---

## Notes

- The Godot window and SillyTavern can run side by side, or you can use OBS window capture to overlay the character on top of the chat.
- All processing is local — no data leaves your machine.
