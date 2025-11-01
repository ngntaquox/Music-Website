package model;

import java.sql.Date;

/**
 * Represents a music album with metadata such as name, image, upload date,
 * total number of tracks, and associated artist.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class Albums {

    // Unique identifier for the album
    private int albumId;

    // URL or path to the album cover image
    private String img;

    // Name/title of the album
    private String name;

    // The date the album was uploaded or released
    private Date uploadDate;

    // Total number of tracks in the album
    private int trackTotal;

    // The artist who created the album
    private Artists artist;

    /**
     * Default constructor
     */
    public Albums() {
    }

    /**
     * Constructor to initialize all attributes.
     *
     * @param albumId Album ID
     * @param img Album cover image
     * @param name Album name
     * @param uploadDate Date of upload
     * @param trackTotal Total number of tracks
     * @param artist Associated artist
     */
    public Albums(int albumId, String img, String name, Date uploadDate, int trackTotal, Artists artist) {
        this.albumId = albumId;
        this.img = img;
        this.name = name;
        this.uploadDate = uploadDate;
        this.trackTotal = trackTotal;
        this.artist = artist;
    }

    /**
     * Alternate constructor with different parameter order.
     */
    public Albums(int albumId, String img, String name, Artists artist, Date uploadDate, int trackTotal) {
        this.albumId = albumId;
        this.img = img;
        this.name = name;
        this.artist = artist;
        this.uploadDate = uploadDate;
        this.trackTotal = trackTotal;
    }

    // Getters and setters for each field
    public int getAlbumId() {
        return albumId;
    }

    public void setAlbumId(int albumId) {
        this.albumId = albumId;
    }

    public String getImg() {
        return img;
    }

    public void setImg(String img) {
        this.img = img;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public Date getUploadDate() {
        return uploadDate;
    }

    public void setUploadDate(Date uploadDate) {
        this.uploadDate = uploadDate;
    }

    public int getTrackTotal() {
        return trackTotal;
    }

    public void setTrackTotal(int trackTotal) {
        this.trackTotal = trackTotal;
    }

    public Artists getArtist() {
        return artist;
    }

    public void setArtist(Artists artist) {
        this.artist = artist;
    }
}
