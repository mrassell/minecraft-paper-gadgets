package com.maheen.gadgets;

import net.kyori.adventure.text.Component;
import net.kyori.adventure.text.format.NamedTextColor;
import org.bukkit.entity.Player;
import org.bukkit.event.EventHandler;
import org.bukkit.event.Listener;
import org.bukkit.event.block.Action;
import org.bukkit.event.player.PlayerInteractEvent;
import org.bukkit.event.player.PlayerQuitEvent;
import org.bukkit.inventory.ItemStack;
import org.bukkit.inventory.meta.ItemMeta;

/**
 * Listens for game events. When a player right-clicks while holding the
 * Flame Trail gadget, we toggle their trail. When a player leaves, we
 * clear them out so we are not tracking ghosts.
 */
public class GadgetListener implements Listener {

    private final TrailManager trailManager;

    public GadgetListener(TrailManager trailManager) {
        this.trailManager = trailManager;
    }

    @EventHandler
    public void onInteract(PlayerInteractEvent event) {
        Action action = event.getAction();
        if (action != Action.RIGHT_CLICK_AIR && action != Action.RIGHT_CLICK_BLOCK) {
            return;
        }

        ItemStack item = event.getItem();
        if (item == null || item.getType() != GadgetCommand.GADGET_MATERIAL) {
            return;
        }

        ItemMeta meta = item.getItemMeta();
        if (meta == null || !GadgetCommand.GADGET_NAME.equals(meta.displayName())) {
            return;
        }

        // Stop the rod from doing anything else and toggle the trail.
        event.setCancelled(true);
        Player player = event.getPlayer();
        boolean nowOn = trailManager.toggle(player);

        if (nowOn) {
            player.sendMessage(Component.text("Trail enabled.", NamedTextColor.GREEN));
        } else {
            player.sendMessage(Component.text("Trail disabled.", NamedTextColor.RED));
        }
    }

    @EventHandler
    public void onQuit(PlayerQuitEvent event) {
        trailManager.remove(event.getPlayer());
    }
}
