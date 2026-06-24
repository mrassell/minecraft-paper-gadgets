# Paper Gadgets

A cosmetic gadget plugin for [Paper](https://papermc.io) Minecraft servers. Run
a command, get a "Flame Trail" item, and right-click it to leave a stream of
flame particles behind you as you move. Inspired by the cosmetic gadgets you see
on classic minigame servers.

I built this to get hands-on with the Paper/Bukkit plugin API rather than just
reading about it, so the code is small on purpose and commented so it's easy to
follow.

## Demo
<https://github.com/user-attachments/assets/ee79be21-0826-4f52-8b1b-f0c145993e0b>

## What it does

- `/gadget` gives you the Flame Trail item
- Right-click the item to toggle your particle trail on or off
- The trail follows you in real time as you walk
- Toggling off stops it instantly, and logging out cleans up after you

## How to try it yourself

You'll need a Paper 1.21.4 server and JDK 21.

1. Build the plugin: `./gradlew build` (Windows: `gradlew.bat build`)
2. Grab the jar from `build/libs/paper-gadgets-1.0.0.jar`
3. Drop it into your server's `plugins/` folder and start the server

4. Join the server, run `/gadget`, select the blaze rod, and right-click

## How it works

The plugin is four small classes, each with one job.

| Class | What it does |
|-------|--------------|
| `GadgetsPlugin`  | The entry point. Paper calls it on startup/shutdown. It wires up the command and the event listener. |
| `GadgetCommand`  | Handles `/gadget`. Builds the renamed item and hands it to the player. |
| `GadgetListener` | Listens for right-clicks. If the player is holding the gadget, it toggles their trail. Also cleans up on logout. |
| `TrailManager`   | Tracks who has a trail active and runs one repeating task that draws particles for all of them. |

### A couple of design decisions worth calling out

**One task, not one-per-player.** Instead of starting a separate timer every
time someone turns their trail on, `TrailManager` keeps a single `Set` of player
UUIDs and runs *one* repeating task that loops over everyone in the set. Cost
scales with how many people are using the gadget, and there's only ever one task
to clean up. Minecraft runs at 20 ticks per second, so the task fires every 5
ticks (4 times a second), which looks smooth without spamming particles.

**Store UUIDs, not Player objects.** A `Player` object stops being valid once
that player logs out, so holding onto one can leak memory or cause bugs. A UUID
is a stable identifier, so the manager keys everything off that and looks up the
live `Player` only when it actually needs it.

**The item identifies itself by name.** When you run `/gadget`, the command
creates a blaze rod and renames it "Flame Trail". The listener then recognizes
the gadget by checking for that exact name and material, so it only reacts to the
real gadget and ignores ordinary blaze rods:

```java
// In GadgetCommand: these are shared so the command and the listener
// agree on exactly what the gadget item looks like.
public static final Material GADGET_MATERIAL = Material.BLAZE_ROD;
public static final Component GADGET_NAME =
        Component.text("Flame Trail", NamedTextColor.GOLD);
```

```java
// In GadgetListener: only react if it's our named gadget, not any blaze rod.
ItemMeta meta = item.getItemMeta();
if (meta == null || !GadgetCommand.GADGET_NAME.equals(meta.displayName())) {
    return;
}
```

Keeping the name and material as shared constants means there's a single source
of truth. If I change the gadget to, say, a stick later, I change it in one place
and both classes stay in sync.

## Built with

- Java 21
- Paper API 1.21.4
- Gradle (wrapper included, so you don't need Gradle installed)

## Notes

This is a learning project and a starting point. The obvious next step is adding
a second gadget (a double-jump or a launch pad) by following the same pattern:
register the item in the command, handle it in the listener, and track its state
in a manager.
