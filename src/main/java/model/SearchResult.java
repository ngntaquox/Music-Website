package model;

/**
 * Represents a single item in the search result. This class is used to unify
 * search results across different types such as tracks, albums, artists, etc.
 * Each item contains metadata like name, image, file path, and artist name.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class SearchResult {

    // Type of the result (e.g., "track", "album", "artist")
    private String type;

    // Unique identifier for the result item (e.g., track ID or album ID)
    private int id;

    // Name of the result (track name, album name, artist name)
    private String name;

    // URL or path to image associated with the result
    private String img;

    // ID of the associated album (nullable if not applicable)
    private Integer albumId;

    // File path for audio playback (only applicable to tracks)
    private String filePath;

    // Name of the artist related to the result
    private String artistName;

    /**
     * Default constructor
     */
    public SearchResult() {
    }

    /**
     * Constructor for simple search result (without file path or artist name).
     *
     * @param type Type of the result item
     * @param id Unique ID
     * @param name Display name
     * @param img Image path or URL
     * @param albumId Album ID (nullable)
     */
    public SearchResult(String type, int id, String name, String img, Integer albumId) {
        this.type = type;
        this.id = id;
        this.name = name;
        this.img = img;
        this.albumId = albumId;
    }

    /**
     * Full constructor with all metadata fields.
     *
     * @param type Type of the result item
     * @param id Unique ID
     * @param name Display name
     * @param img Image path or URL
     * @param albumId Album ID (nullable)
     * @param filePath Path to audio file
     * @param artistName Name of associated artist
     */
    public SearchResult(String type, int id, String name, String img, Integer albumId, String filePath, String artistName) {
        this.type = type;
        this.id = id;
        this.name = name;
        this.img = img;
        this.albumId = albumId;
        this.filePath = filePath;
        this.artistName = artistName;
    }

    // -------------------- Getters and Setters --------------------
    public String getFilePath() {
        return filePath;
    }

    public void setFilePath(String filePath) {
        this.filePath = filePath;
    }

    public String getArtistName() {
        return artistName;
    }

    public void setArtistName(String artistName) {
        this.artistName = artistName;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getImg() {
        return img;
    }

    public void setImg(String img) {
        this.img = img;
    }

    public Integer getAlbumId() {
        return albumId;
    }

    public void setAlbumId(Integer albumId) {
        this.albumId = albumId;
    }

    @Override
    public String toString() {
        return "SearchResult{"
                + "type='" + type + '\''
                + ", id=" + id
                + ", name='" + name + '\''
                + ", img='" + img + '\''
                + ", albumId=" + albumId
                + '}';
    }
}
