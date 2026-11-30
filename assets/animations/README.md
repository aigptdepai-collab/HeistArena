# Animations (Mixamo FBX, Without Skin)

The animation FBX files must be retargeted to the same humanoid profile as `assets/characters/Ty.fbx` before the game loads them.

## Important: do not enable runtime loading before retargeting

In `player.gd`, `auto_load_animations` is intentionally `false`. Raw FBX animation tracks can point to the source skeleton and deform or miss parts of Ty. Turn this on only after completing the import setup below for Ty and every animation FBX.

## Required Godot 4.7.2 import setup

Repeat these steps for `Ty.fbx` and each FBX in this folder:

1. Select the FBX in the FileSystem dock, then open the **Import** dock.
2. Open **Advanced** / **Advanced Import Settings**.
3. Select the **Skeleton3D** node in the scene tree.
4. Under **Retarget**, create a new **BoneMap** and set its profile to **SkeletonProfileHumanoid**.
5. Check the humanoid mapping. Fix any missing or red/magenta required bones before continuing.
6. Under **Bone Renamer**, enable **Rename Bones**.
7. Enable **Unique Node** and use exactly the same skeleton name for every file: **GeneralSkeleton**.
8. Under **Rest Fixer**, use **Overwrite Axis** for a standard Mixamo humanoid in T-pose. Enable **Normalize Position Tracks** to reduce foot sliding between differently sized rigs.
9. Apply the settings and click **Reimport**.

Do not force these settings on a non-humanoid rig or a model whose original bone rest is important. The model and animation files here are intended to be Mixamo humanoid assets, but the result still needs to be checked in the editor.

## Clips used by the player

| State | File |
|---|---|
| idle | Idle.fbx |
| walk | Walking.fbx |
| run | Run Forward.fbx |
| walk_back | Walking Backwards.fbx |
| strafe_left | Strafe Left.fbx |
| strafe_right | Strafe Right.fbx |
| crouch_idle | Idle Crouching Aiming.fbx |
| crouch_walk | Crouch Walking.fbx |
| jump | Rifle Jump.fbx |
| death | Death.fbx |
| hit | Hit Reaction.fbx |
| fire | Firing Rifle standing.fbx |
| fire_run | Firing Rifle running.fbx |
| aim | Rifle Aiming Idle.fbx |
| reload | Reloading.fbx |

## Final check before enabling

1. Open Ty and preview a retargeted clip on its Skeleton3D.
2. Confirm the whole body moves together: torso, arms, hands, legs and feet.
3. Confirm the feet stay near the floor and the mesh does not stretch or disappear.
4. Only after the preview is correct, set `auto_load_animations = true` in `player.gd` and run the game.

The player script now cross-fades between clips and adjusts locomotion playback speed to the actual movement speed. These runtime improvements do not replace the required skeleton retargeting.
