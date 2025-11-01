package model;

import java.util.Date;

/**
 * Represents the relationship between a track and a playlist.
 * Used to track which song is in which playlist and when it was added.
 * 
 * @author Group 4 - SE1902 10/06/2025
 */
public class PlaylistTracks {

    // The playlist to which the track belongs
    private Playlists playlist;

    // The track that was added to the playlist
    private Tracks track;

    // The date and time when the track was added to the playlist
    private Date addedAt;

    /** Default constructor */
    public PlaylistTracks() {
    }

    /**
     * Full constructor with playlist, track, and timestamp.
     * 
     * @param playlist The playlist that contains the track
     * @param track    The track being added
     * @param addedAt  The timestamp when the track was added
     */
    public PlaylistTracks(Playlists playlist, Tracks track, Date addedAt) {
        this.playlist = playlist;
        this.track = track;
        this.addedAt = addedAt;
    }

    /**
     * Constructor without playlist info (used when only track and time are known).
     * 
     * @param track    The track being added
     * @param addedAt  The timestamp when the track was added
     */
    public PlaylistTracks(Tracks track, Date addedAt) {
        this.track = track;
        this.addedAt = addedAt;
    }

    // --------- Getters and Setters ---------

    public Playlists getPlaylist() {
        return playlist;
    }

    public void setPlaylist(Playlists playlist) {
        this.playlist = playlist;
    }

    public Tracks getTrack() {
        return track;
    }

    public void setTrack(Tracks track) {
        this.track = track;
    }

    public Date getAddedAt() {
        return addedAt;
    }

    public void setAddedAt(Date addedAt) {
        this.addedAt = addedAt;
    }
}
