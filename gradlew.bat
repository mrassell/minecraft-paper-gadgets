package com.maheen.gadgets;

import org.bukkit.Location;
import org.bukkit.Particle;
import org.bukkit.entity.Player;
import org.bukkit.scheduler.BukkitTask;

import java.util.HashSet;
import java.util.Set;
import java.util.UUID;

/**
 * Keeps track of which players have their trail turned on, and runs a
 * repeating task that spawns particles behind each of them.
 *
 * We store players by UUID rather than by the Player object, because a
 * Player object becomes invalid once they log out. A UUID is stable.
 */
public class TrailManager {

    private final GadgetsPlugin plugin;
    private final Set<UUID> active = new HashSet<>();
    private BukkitTask task;

    public TrailManager(GadgetsPlugin plugin) {
        this.plugin = plugin;
        startTask();
    }

    /**
     * Starts a repeating server task. Minecraft runs at 20 ticks per second,
     * so a period of 5 ticks means this fires 4 times every second.
     */
    private void startTask() {
        this.task = plugin.getServer().getScheduler()
                .runTaskTimer(plugin, this::spawnTrails, 0L, 5L);
    }

    private void spawnTrails() {
        for (UUID id : active) {
            Player player = plugin.getServer().getPlayer(id);
            if (player == null || !player.isOnline()) {
                continue;
            }
            Location loc = player.getLocation();
            // Spawn 5 flame particles slightly above the player's feet,
            // spread out a little so it looks like a trail and not a dot.
            player.getWorld().spawnParticle(
                    Particle.FLAME,
                    loc.getX(), loc.getY() + 0.1, loc.getZ(),
                    5,            // count
                    0.2, 0.1, 0.2, // x/y/z spread
                    0.01);        // speed
        }
    }

    /** Turns the trail on if it was off, off if it was on. Returns the new state. */
    public boolean toggle(Player player) {
        UUID id = player.getUniqueId();
        if (active.contains(id)) {
            active.remove(id);
            return false;
        }
        active.add(id);
        return true;
    }

    public void remove(Player player) {
        active.remove(player.getUniqueId());
    }

    /** Called on shutdown so we don't leave a task running. */
    public void stopAll() {
        active.clear();
        if (task != null) {
            task.cancel();
        }
    }
}
