package model;

import java.util.Date;

/**
 * Represents the listening history of a track. A record is created when a user
 * or artist listens to a specific track, along with the timestamp of the event.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class History {

    // Unique identifier for the history record
    private int historyId;

    // The user who listened to the track (can be null if artist listened)
    private Users user;

    // The artist who listened to the track (can be null if user listened)
    private Artists artist;

    // The track that was played
    private Tracks track;

    // The exact date and time the track was listened to
    private Date listenedAt;

    /**
     * Default constructor
     */
    public History() {
    }

    /**
     * Full constructor to initialize all fields.
     *
     * @param historyId Unique ID of the history record
     * @param user The user who listened to the track (nullable)
     * @param artist The artist who listened to the track (nullable)
     * @param track The track that was listened to
     * @param listenedAt Timestamp of the listening activity
     */
    public History(int historyId, Users user, Artists artist, Tracks track, Date listenedAt) {
        this.historyId = historyId;
        this.user = user;
        this.artist = artist;
        this.track = track;
        this.listenedAt = listenedAt;
    }

    // --------- Getters and Setters ---------
    public int getHistoryId() {
        return historyId;
    }

    public void setHistoryId(int historyId) {
        this.historyId = historyId;
    }

    public Users getUser() {
        return user;
    }

    public void setUser(Users user) {
        this.user = user;
    }

    public Artists getArtist() {
        return artist;
    }

    public void setArtist(Artists artist) {
        this.artist = artist;
    }

    public Tracks getTrack() {
        return track;
    }

    public void setTrack(Tracks track) {
        this.track = track;
    }

    public Date getListenedAt() {
        return listenedAt;
    }

    public void setListenedAt(Date listenedAt) {
        this.listenedAt = listenedAt;
    }
}
