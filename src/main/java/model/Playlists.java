package model;

/**
 * Represents a user-created playlist. Each playlist belongs to a user and has a
 * unique name and ID.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class Playlists {

    // Unique identifier for the playlist
    private int playlistId;

    // The user who created/owns this playlist
    private Users user;

    // The name/title of the playlist
    private String name;

    /**
     * Default constructor
     */
    public Playlists() {
    }

    /**
     * Constructor with ID and name only (user may be set separately).
     *
     * @param playlistId The unique ID of the playlist
     * @param name The name of the playlist
     */
    public Playlists(int playlistId, String name) {
        this.playlistId = playlistId;
        this.name = name;
    }

    /**
     * Constructor for creating a playlist with only a name (e.g., before saving
     * to DB).
     *
     * @param name The name of the playlist
     */
    public Playlists(String name) {
        this.name = name;
    }

    /**
     * Full constructor with all fields.
     *
     * @param playlistId The unique ID of the playlist
     * @param user The user who owns the playlist
     * @param name The name of the playlist
     */
    public Playlists(int playlistId, Users user, String name) {
        this.playlistId = playlistId;
        this.user = user;
        this.name = name;
    }

    // --------- Getters and Setters ---------
    public int getPlaylistId() {
        return playlistId;
    }

    public void setPlaylistId(int playlistId) {
        this.playlistId = playlistId;
    }

    public Users getUser() {
        return user;
    }

    public void setUser(Users user) {
        this.user = user;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }
}
