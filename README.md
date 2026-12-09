# TVF Libs for Godot
Various Godot nodes and docks I've made for personal use. You're welcome to use them in your project!

**These have not been extensively tested, so create a backup of your project before adding this as an addon!**

## Nodes:
- **DataLoader:** A node used to easily retrieve all file paths that have the specified extension within a given directory or directories, including all subdirectories.
- **NodeHolder:** Allows a child `Node2D` to act as if it were a `Control`.
- **PipMeter:** A bar or grid made of icons that change when the meter's `value` changes.
- **SceneTransferButton:** A button that changes the current scene to a `PackedScene` when pressed.
- **VisibilityButton:** A button that changes a `Node`'s visibility when pressed.

## Docks:
- **Quick Setup:** A dock with options for quickly setting up a new project. Includes resolution and window mode settings, the option to disable converting text resources to binary on export, and the option to automatically create a new script at `res://globals.gd` and add it as an autoload singleton. 
  - **Note that pressing the "Initialize Project Settings" button will *override* some of your project's settings with the values specified in the dock!** You can close the dock to avoid altering your project's settings, and the rest of the addon will still work fine!