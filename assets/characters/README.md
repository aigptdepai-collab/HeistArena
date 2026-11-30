# Characters

Main character model: **Ty.fbx** (Mixamo)

## Import steps in Godot 4

1. Select `assets/characters/Ty.fbx` in the FileSystem dock.
2. In the Import dock:
   - **Import As**: Scene
   - Enable **Animation** if available
   - Click **Reimport**
3. Double-click `Ty.fbx` to open it as a scene and check that it has:
   - `Skeleton3D`
   - `AnimationPlayer` (may only contain T-Pose at first)

## Adding animation FBX files

Your locomotion clips are in `assets/animations/` (Without Skin).

### Recommended workflow

1. Open the imported `Ty` scene (or create `ty_player.tscn` from it).
2. Select the `AnimationPlayer` node.
3. For each animation FBX (Idle, Walking, Run Forward, ...):
   - In Godot 4.2+: use **Animation → Manage Animations / Animation Library**
   - Or import each anim FBX as a scene, copy its animation into an `AnimationLibrary`, and assign that library to Ty's AnimationPlayer.
4. Rename clips if needed so names contain keywords like:
   - `Idle`, `Walking`, `Run Forward`, `Crouch Walking`, `Rifle Jump`, `Strafe Left`, `Strafe Right`, `Walking Backwards`

`player.gd` automatically maps these names to movement states.

## Scale

Mixamo models are in centimeters. The player script applies `scale = 0.01` by default.

## First-person note

The camera is first-person. The body is visible for testing animations.
If the head clips the camera, lower `character_y_offset` or hide the head mesh later.
