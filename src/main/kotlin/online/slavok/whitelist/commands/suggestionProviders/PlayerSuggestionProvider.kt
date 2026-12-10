package online.slavok.whitelist.commands.suggestionProviders

import com.mojang.brigadier.context.CommandContext
import com.mojang.brigadier.exceptions.CommandSyntaxException
import com.mojang.brigadier.suggestion.SuggestionProvider
import com.mojang.brigadier.suggestion.Suggestions
import com.mojang.brigadier.suggestion.SuggestionsBuilder
//? if >=1.22 {
/*import net.minecraft.commands.CommandSourceStack as ServerCommandSource*/
//?} else {
import net.minecraft.server.command.ServerCommandSource
//?}
import java.util.concurrent.CompletableFuture


class PlayerSuggestionProvider : SuggestionProvider<ServerCommandSource> {
    @Throws(CommandSyntaxException::class)
    override fun getSuggestions(
        context: CommandContext<ServerCommandSource>,
        builder: SuggestionsBuilder
    ): CompletableFuture<Suggestions> {
        val source = context.source
        //? if >=1.22 {
        /*// 26.4 dropped CommandSourceStack#getOnlinePlayerNames; the player list is
        // the same data and stable across the whole 26.x line.
        val playerNames = source.server.playerList.players.map { it.gameProfile.name }*/
        //?} else {
        val playerNames = source.playerNames
        //?}
        for (playerName in playerNames) {
            builder.suggest(playerName)
        }
        return builder.buildFuture()
    }
}