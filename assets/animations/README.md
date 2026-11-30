# Animations (Mixamo, Without Skin)

These FBX clips are retargeted onto the main character (`assets/characters/Ty.fbx`).

## Current clips

| Logical state   | File                    |
|-----------------|-------------------------|
| idle            | Idle.fbx, Rifle Idle.fbx |
| walk            | Walking.fbx             |
| run             | Run Forward.fbx         |
| walk_back       | Walking Backwards.fbx   |
| strafe_left     | Strafe Left.fbx         |
| strafe_right    | Strafe Right.fbx        |
| crouch_idle     | Idle Crouching Aiming.fbx |
| crouch_walk     | Crouch Walking.fbx      |
| jump            | Rifle Jump.fbx          |
| death           | Death.fbx               |
| hit             | Hit Reaction.fbx        |
| aim / fire      | Rifle Aiming Idle, Firing Rifle ... |
| reload          | Reloading.fbx, Reload walking.fbx |

## How to attach them to Ty

1. Import each FBX (Godot creates an imported scene).
2. Open Ty's `AnimationPlayer`.
3. Add the clips into one AnimationLibrary used by the player.
4. Keep clip names close to the table above so `player.gd` can auto-detect them.

After setup, run the game and watch the Output panel for:
`Player animations mapped: { ... }`
