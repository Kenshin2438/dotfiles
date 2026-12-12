pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.Mpris

Singleton {
    readonly property list<MprisPlayer> players: Mpris.players.values.filter(
        player => player.dbusName !== "org.mpris.MediaPlayer2.playerctld"
    )
    readonly property MprisPlayer playingPlayer: players.find(candidate => candidate.isPlaying) ?? null
    readonly property MprisPlayer player: selectedPlayer
        ?? playingPlayer
        ?? (lastPlayingPlayer?.playbackState === MprisPlaybackState.Paused ? lastPlayingPlayer : null)
        ?? players.find(candidate => candidate.playbackState === MprisPlaybackState.Paused)
        ?? players[0] ?? null

    property MprisPlayer selectedPlayer: null
    property MprisPlayer lastPlayingPlayer: null

    function select(candidate: MprisPlayer): void {
        if (players.includes(candidate))
            selectedPlayer = candidate;
    }

    onPlayersChanged: {
        if (selectedPlayer && !players.includes(selectedPlayer))
            selectedPlayer = null;
        if (lastPlayingPlayer && !players.includes(lastPlayingPlayer))
            lastPlayingPlayer = null;
    }

    // Pausing should not switch the controls to an unrelated paused player.
    onPlayingPlayerChanged: {
        if (playingPlayer)
            lastPlayingPlayer = playingPlayer;
    }
}
