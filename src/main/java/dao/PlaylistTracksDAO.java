/*
 * PlaylistTracksDAO is responsible for managing the relationships between playlists and tracks.
 * It performs CRUD operations on the PLAYLIST_TRACKS table, allowing retrieval, insertion, deletion, 
 * and validation of tracks in playlists.
 */
package dao;

import db.DBContext;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Albums;
import model.Artists;
import model.Tracks;

/**
 * @author Group 4
 */
public class PlaylistTracksDAO extends DBContext {

    // Empty constructor, no special initialization required
    public PlaylistTracksDAO() {
    }

    // Retrieves all tracks associated with a given playlist ID
    public List<Tracks> getAllTrackInPlaylist(int id) {
        String sql = "SELECT tr.track_id, tr.img, tr.name, tr.upload_date, tr.duration, tr.artist_id, tr.album_id "
                + "FROM PLAYLIST_TRACKS pt "
                + "JOIN TRACKS tr ON pt.track_id = tr.track_id "
                + "WHERE playlist_id = ?";
        List<Tracks> list = new ArrayList<>();
        ArtistDAO ardao = new ArtistDAO(); // Used to fetch artist details for each track
        AlbumDAO aldao = new AlbumDAO();   // Used to fetch album details for each track
        try {
            Object[] params = {id};
            ResultSet rs = this.executeSelectQuery(sql, params);
            while (rs.next()) {
                // For each track, fetch related artist and album, then build a Tracks object
                Artists artist = ardao.getArtistById(rs.getInt(6));
                Albums album = aldao.getAlbumById(rs.getInt(7));
                list.add(new Tracks(
                        rs.getInt(1), // Track ID
                        rs.getString(2), // Image URL
                        rs.getString(3), // Track name
                        rs.getDate(4), // Upload date
                        rs.getString(5), // Duration
                        artist, // Related Artist object
                        album // Related Album object
                ));
            }
            return list;
        } catch (SQLException ex) {
            return null; // Returns null if query fails
        }
    }

    // Adds a track to a specific playlist with the current date as the added_at field
    public int addTrackInPlaylist(int trackId, int playlistId) {
        String sql = "INSERT INTO PLAYLIST_TRACKS (playlist_id, track_id, added_at) VALUES (?, ?, GETDATE())";
        try {
            Object[] params = {playlistId, trackId};
            return this.executeQuery(sql, params); // Returns number of affected rows
        } catch (SQLException ex) {
            return 0; // Returns 0 if insertion fails
        }
    }

    // Removes a specific track from a specific playlist
    public void deleteTrackFromPlaylist(int trackId, int playlistId) {
        String sql = "DELETE FROM PLAYLIST_TRACKS WHERE track_id = ? AND playlist_id = ?";
        try {
            Object[] params = {trackId, playlistId};
            int rs = this.executeQuery(sql, params);
        } catch (SQLException e) {
            e.printStackTrace(); // Prints stack trace on error
        }
    }

    // Checks whether a specific track exists in a specific playlist
    public boolean ifTrackInPlaylist(int trackId, int playlistId) {
        String sql = "SELECT playlist_id FROM PLAYLIST_TRACKS WHERE playlist_id = ? AND track_id = ?";
        try {
            Object[] params = {playlistId, trackId};
            ResultSet rs = this.executeSelectQuery(sql, params);
            return rs.next(); // Returns true if at least one matching record is found
        } catch (SQLException ex) {
            return false; // Returns false on error
        }
    }
}
