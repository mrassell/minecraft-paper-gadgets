package com.maheen.gadgets;

import org.bukkit.plugin.java.JavaPlugin;

/**
 * Entry point of the plugin. Paper calls onEnable() when the server
 * loads the plugin and onDisable() when it shuts down.
 */
public final class GadgetsPlugin extends JavaPlugin {

    private TrailManager trailManager;

    @Override
    public void onEnable() {
        // The TrailManager holds all the gadget state and the particle loop.
        this.trailManager = new TrailManager(this);

        // Wire up the /gadget command to the class that handles it.
        getCommand("gadget").setExecutor(new GadgetCommand(trailManager));

        // Register the listener so right-clicks reach our code.
        getServer().getPluginManager()
                .registerEvents(new GadgetListener(trailManager), this);

        getLogger().info("Gadgets enabled.");
    }

    @Override
    public void onDisable() {
        if (trailManager != null) {
            trailManager.stopAll();
        }
        getLogger().info("Gadgets disabled.");
    }
}
