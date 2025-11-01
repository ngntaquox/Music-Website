/*
 * PlaylistDAO is responsible for performing CRUD operations on the PLAYLISTS table.
 * It provides methods to manage user playlists, fetch playlist details, and manipulate data such as adding tracks, 
 * editing playlist names, or deleting playlists.
 */
package dao;

import db.DBContext;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Playlists;

/**
 * @author Group 4
 */
public class PlaylistDAO extends DBContext {

    // Constructor (empty, no initialization required for now)
    public PlaylistDAO() {
    }

    // Retrieves all playlists for a specific user by user_id
    public List<Playlists> getAllPlaylistOfUser(int id) {
        List<Playlists> list = new ArrayList<>();
        UserDAO udao = new UserDAO(); // Unused object (redundant)
        String sql = "SELECT pl.playlist_id, pl.name, pl.user_id "
                + "FROM PLAYLISTS pl "
                + "JOIN USERS us ON us.user_id = pl.user_id "
                + "WHERE us.user_id = ?";
        try {
            Object[] params = {id};
            ResultSet rs = this.executeSelectQuery(sql, params);
            while (rs.next()) {
                // Create Playlists object using ID and name (user_id not used in constructor here)
                Playlists playlist = new Playlists(rs.getInt(1), rs.getString(2));
                list.add(playlist);
            }
            return list;
        } catch (SQLException ex) {
            return null; // Returns null in case of SQL error
        }
    }

    // Adds a new playlist for a given user with a generated playlist_id
    public int addPlaylistForUser(int id, String name) {
        String sql = "INSERT INTO PLAYLISTS (playlist_id, user_id, name) "
                + "VALUES ((SELECT ISNULL(MAX(playlist_id), 0) + 1 FROM PLAYLISTS), ?, ?)";
        Object[] params = {id, name};
        try {
            return this.executeQuery(sql, params); // Returns number of affected rows
        } catch (SQLException ex) {
            return 0; // Returns 0 if insert fails
        }
    }

    // Fetches the image for the first track in a playlist (for playlist cover image)
    public String getImgForPlaylist(int id) {
        String sql = "SELECT tr.img "
                + "FROM PLAYLISTS pl "
                + "JOIN PLAYLIST_TRACKS pt ON pl.playlist_id = pt.playlist_id "
                + "JOIN TRACKS tr ON tr.track_id = pt.track_id "
                + "WHERE pl.playlist_id = ?";
        try {
            Object[] params = {id};
            ResultSet rs = this.executeSelectQuery(sql, params);
            if (rs.next()) {
                return rs.getString(1); // Returns the first image found
            }
        } catch (SQLException ex) {
            return null; // Returns null if error occurs
        }
        return null;
    }

    // Retrieves the name of a playlist by playlist_id
    public String getPlaylistName(int id) {
        String sql = "SELECT pl.name FROM PLAYLISTS pl WHERE pl.playlist_id = ?";
        try {
            Object[] params = {id};
            ResultSet rs = this.executeSelectQuery(sql, params);
            if (rs.next()) {
                return rs.getString(1);
            }
        } catch (SQLException ex) {
            return null;
        }
        return null;
    }

    // Deletes a playlist by playlist_id (also needs cascade deletion for associated tracks in another DAO)
    public void deletePlaylist(int playlistId) {
        String sql = "DELETE FROM Playlists WHERE playlist_id = ?";
        try {
            Object[] params = {playlistId};
            int rs = this.executeQuery(sql, params);
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    // Updates the name of a playlist by playlist_id
    public void editPlaylist(int playlistId, String playlistName) {
        String sql = "UPDATE PLAYLISTS SET name = ? WHERE playlist_id = ?";
        try {
            Object[] params = {playlistName, playlistId};
            int rs = this.executeQuery(sql, params);
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
    }

    // Retrieves playlists of a user where a specific track is not already present (for adding a new track)
    public List<Playlists> getPlaylistForAdd(int userId, int trackId) {
        String sql = "SELECT pl.playlist_id, pl.name, pl.user_id "
                + "FROM PLAYLISTS pl "
                + "JOIN USERS us ON us.user_id = pl.user_id "
                + "WHERE us.user_id = ? AND NOT EXISTS ( "
                + "    SELECT 1 FROM PLAYLIST_TRACKS pt "
                + "    WHERE pt.playlist_id = pl.playlist_id AND pt.track_id = ?)";
        List<Playlists> list = new ArrayList<>();
        try {
            Object[] params = {userId, trackId};
            ResultSet rs = this.executeSelectQuery(sql, params);
            while (rs.next()) {
                Playlists playlist = new Playlists(rs.getInt(1), rs.getString(2));
                list.add(playlist);
            }
            return list;
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return null;
    }

    // Retrieves the user_id that owns a specific playlist
    public int userOfPlaylist(int playlistId) {
        String sql = "SELECT pl.user_id FROM PLAYLISTS pl WHERE pl.playlist_id = ?";
        try {
            Object[] params = {playlistId};
            ResultSet rs = this.executeSelectQuery(sql, params);
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return 0; // Returns 0 if not found or error occurs
    }
}
