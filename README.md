package com.maheen.gadgets;

import net.kyori.adventure.text.Component;
import net.kyori.adventure.text.format.NamedTextColor;
import org.bukkit.Material;
import org.bukkit.command.Command;
import org.bukkit.command.CommandExecutor;
import org.bukkit.command.CommandSender;
import org.bukkit.entity.Player;
import org.bukkit.inventory.ItemStack;
import org.bukkit.inventory.meta.ItemMeta;

import java.util.List;

/**
 * Handles the /gadget command. Running it gives the player a blaze rod
 * that has been renamed to "Flame Trail". The listener later checks for
 * that name to know the player is holding our gadget.
 */
public class GadgetCommand implements CommandExecutor {

    // Shared so the command and the listener agree on the exact name/material.
    public static final Material GADGET_MATERIAL = Material.BLAZE_ROD;
    public static final Component GADGET_NAME =
            Component.text("Flame Trail", NamedTextColor.GOLD);

    private final TrailManager trailManager;

    public GadgetCommand(TrailManager trailManager) {
        this.trailManager = trailManager;
    }

    @Override
    public boolean onCommand(CommandSender sender, Command command,
                             String label, String[] args) {
        if (!(sender instanceof Player player)) {
            sender.sendMessage("Only players can use this command.");
            return true;
        }

        ItemStack gadget = new ItemStack(GADGET_MATERIAL);
        ItemMeta meta = gadget.getItemMeta();
        meta.displayName(GADGET_NAME);
        meta.lore(List.of(
                Component.text("Right-click to toggle your trail", NamedTextColor.GRAY)));
        gadget.setItemMeta(meta);

        player.getInventory().addItem(gadget);
        player.sendMessage(
                Component.text("You received the Flame Trail gadget!", NamedTextColor.GREEN));
        return true;
    }
}
