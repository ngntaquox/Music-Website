package model;

import java.util.Date;

/**
 * Represents a comment on a track, which may be posted by either a user or an
 * artist. Each comment contains content, author info, the associated track, and
 * a timestamp.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class Comments {

    // Unique identifier for the comment
    private int commentId;

    // The track this comment belongs to
    private Tracks track;

    // The user who posted the comment (can be null if posted by an artist)
    private Users user;

    // The artist who posted the comment (can be null if posted by a user)
    private Artists artist;

    // The textual content of the comment
    private String content;

    // The date and time the comment was created
    private Date createdAt;

    /**
     * Default constructor
     */
    public Comments() {
    }

    /**
     * Full constructor with all fields.
     *
     * @param commentId Unique ID for the comment
     * @param track The track being commented on
     * @param user The user author (can be null)
     * @param artist The artist author (can be null)
     * @param content The body of the comment
     * @param createdAt Timestamp when the comment was created
     */
    public Comments(int commentId, Tracks track, Users user, Artists artist, String content, Date createdAt) {
        this.commentId = commentId;
        this.track = track;
        this.user = user;
        this.artist = artist;
        this.content = content;
        this.createdAt = createdAt;
    }

    // --------- Getters and Setters ---------
    public int getCommentId() {
        return commentId;
    }

    public void setCommentId(int commentId) {
        this.commentId = commentId;
    }

    public Tracks getTrack() {
        return track;
    }

    public void setTrack(Tracks track) {
        this.track = track;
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

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }
}
