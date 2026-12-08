package example.mymod;

import dev.danielstephenson.arbor.api.ArborMod;
import dev.danielstephenson.arbor.api.ArgType;
import dev.danielstephenson.arbor.api.ModContext;
import dev.danielstephenson.arbor.api.Side;

/** A starting point: a config value, a join message and /hello on the server, a HUD line on the client. */
public final class MyMod implements ArborMod {
    @Override
    public String id() {
        return "my-mod";
    }

    @Override
    public void onLoad(ModContext context) {
        String greeting = context.config().get("greeting", "Welcome");
        context.logger().info("loaded on the " + context.side());

        if (context.side() == Side.SERVER) {
            context.events().onPlayerJoin(player -> player.sendMessage(greeting + ", " + player.name() + "!"));
            context.commands().command("hello").optionalArgument("name", ArgType.WORD).executes(sender -> {
                String who = sender.args().has("name") ? sender.args().string("name") : sender.name();
                sender.reply(greeting + ", " + who + "!");
            });
        } else {
            context.clientEvents().onHudText(hud -> hud.text("my-mod is loaded", 4, 4, 0xFFFFFF));
        }
    }
}
