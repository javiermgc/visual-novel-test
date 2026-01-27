# Visual Novel Puzzle Prototype

## Project Overview

This project is a Godot 4.5 game prototype combining visual novel elements with a tactile word-building puzzle mechanic. It draws aesthetic inspiration from games like "Florence" and "Bury Me, My Love," featuring a pastel color palette, handwritten typography, and organic animations.

**Core Mechanic:** The player drags scattered word pieces to reconstruct the sentence "I wish you were here" into designated slots. Upon completion, the sentence is "sent" as a message in the in-game chat interface, accompanied by a heartbeat animation and a smooth fade-out.

## Architecture & Key Files

The project is built using Godot Engine (v4.5.1) and GDScript.

### Core Scenes & Scripts

*   **`PuzzleLevel.tscn` / `PuzzleLevel.gd`**
    *   **Role:** The main game controller and scene.
    *   **Responsibilities:**
        *   Instantiates and scatters `WordPiece` scenes.
        *   Creates `WordSlot` placeholders.
        *   Manages drag-and-drop logic (finding closest slots, snapping).
        *   Checks win conditions.
        *   Orchestrates the "win" sequence: creating the chat message, playing the "lub-dub" heartbeat animation, and fading out the puzzle UI.
*   **`ChatUI.tscn` / `ChatUI.gd`**
    *   **Role:** The non-interactive chat interface displayed above the puzzle.
    *   **Responsibilities:**
        *   Displays a conversation history using `PanelContainer` styles.
        *   `add_sent_message(text)`: Dynamically adds a new user message bubble with a pop-in `Tween` animation.
*   **`WordPiece.tscn` / `WordPiece.gd`**
    *   **Role:** The draggable UI element representing a single word.
    *   **Responsibilities:**
        *   Handles input events for dragging.
        *   Emits signals: `drag_started`, `dragging` (with position), and `drag_ended`.
        *   Visual feedback: Scales up when dragged, moves to front.
*   **`WordSlot.gd`**
    *   **Role:** A custom `Control` node for word placeholders.
    *   **Responsibilities:**
        *   Uses custom `_draw()` logic to render a dashed, rounded rectangle.
        *   Supports a "highlighted" state (turning blue and thickening) when a word is dragged over it.

### Visual Assets & Effects

*   **`PaperShader.gdshader`**: A fragment shader applied to the background `ColorRect` to generate a subtle, grainy paper texture.
*   **`IndieFlower-Regular.ttf`**: The handwritten font used for all text elements to maintain the "sketchbook" aesthetic.

## Building and Running

1.  **Prerequisites:** Ensure Godot Engine 4.5+ is installed.
2.  **Open Project:** Open the `project.godot` file in the Godot Editor.
3.  **Run:** Press `F5` or click the "Run Project" button. The main scene is configured as `PuzzleLevel.tscn`.

## Development Conventions

*   **Input Handling:** Input is handled via `_gui_input` in `WordPiece.gd` and propagated to the main controller via signals.
*   **Animations:** All animations (pop-ins, heartbeats, fades) are implemented programmatically using Godot's `Tween` system for fluid, interruptible transitions.
*   **UI Layout:** Heavy reliance on `Container` nodes (`HBoxContainer`, `VBoxContainer`, `MarginContainer`) to maintain responsive layouts.
*   **Style:** The visual style is defined by flat styleboxes with rounded corners and specific pastel hex colors (e.g., `#dff2d6` for sent messages).
