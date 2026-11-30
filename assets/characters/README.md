# Characters

Main character model: **Ty.fbx** (Mixamo)

## Import Ty in Godot 4.7.2

1. Select `assets/characters/Ty.fbx` in the FileSystem dock.
2. Open the **Import** dock and then **Advanced Import Settings**.
3. Select the **Skeleton3D** node.
4. Under **Retarget**, create a **BoneMap** and choose **SkeletonProfileHumanoid**.
5. Check the humanoid bone mapping. Resolve missing or red/magenta required bones.
6. Under **Bone Renamer**, enable **Rename Bones** and **Unique Node**.
7. Set the unique skeleton name to exactly **GeneralSkeleton**. Use this same name for every Mixamo animation FBX in `assets/animations/`.
8. Under **Rest Fixer**, use **Overwrite Axis** for a standard Mixamo T-pose model. Enable **Normalize Position Tracks**.
9. Apply and **Reimport**. Open the imported Ty scene and confirm it contains a visible mesh, a `Skeleton3D`, and an `AnimationPlayer`.

## Scale and placement

The player script currently uses `character_scale = 1.0` because that is the value at which Ty became visible in the current project. Do not change it back to 0.01 without checking the imported model size in the running scene.

## Animation compatibility

The separate Mixamo FBX clips are not safe to play on Ty until both Ty and every clip use the same humanoid BoneMap and the same unique skeleton name (**GeneralSkeleton**). Follow `assets/animations/README.md`.

In `player.gd`, `auto_load_animations` remains disabled until the retargeted clips have been previewed successfully. After that check, it can be enabled.

## First-person note

The camera is first-person. The body is visible for testing animation quality. If the head clips into the camera, adjust the camera/body presentation separately after the skeleton and animations are working.
