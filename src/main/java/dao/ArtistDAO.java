/*
 * ArtistDAO handles database operations for the ARTISTS table.
 * This class includes CRUD operations (Create, Read, Update, Delete) and additional
 * methods for authentication, pagination, and validation. It extends DBContext to
 * use shared connection and query utilities.
 */
package dao;

import db.DBContext;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Artists;
import util.HashPwdUtil;
import util.PaginationUtil;

/**
 * @author Group 4
 */
public class ArtistDAO extends DBContext {

    // Retrieves all artists (basic fields only: name, artist_id, img)
    public List<Artists> getAll() {
        List<Artists> list = new ArrayList<>();
        String query = "SELECT name, artist_id, img FROM ARTISTS";
        try {
            // Executes query without parameters
            ResultSet rs = executeSelectQuery(query, null);
            while (rs.next()) {
                // Build Artists object from result set
                String name = rs.getString("name");
                String img = rs.getString("img");
                int id = rs.getInt("artist_id");
                Artists ar = new Artists(id, name, img);
                list.add(ar);
            }
            return list;
        } catch (SQLException ex) {
            Logger.getLogger(ArtistDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    // Retrieves paginated list of artists (full details) using OFFSET/FETCH
    public List<Artists> getAll(int page) {
        List<Artists> list = new ArrayList<>();
        int offset = (page - 1) * PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE;
        String query = "SELECT artist_id, img, name, email, password, user_name, track_total, album_total "
                + "FROM ARTISTS ORDER BY artist_id ASC OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        try {
            Object[] params = {offset, PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE};
            ResultSet rs = executeSelectQuery(query, params);
            while (rs.next()) {
                // Populate full artist object
                Artists ar = new Artists(
                        rs.getInt("artist_id"),
                        rs.getString("img"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("user_name"),
                        rs.getInt("track_total"),
                        rs.getInt("album_total")
                );
                list.add(ar);
            }
        } catch (SQLException ex) {
            Logger.getLogger(ArtistDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return list;
    }

    // Retrieves a single artist by artist_id (partial details)
    public Artists getArtistById(int id) {
        Artists artist = null;
        try {
            String sql = "SELECT * FROM ARTISTS WHERE artist_id=?";
            PreparedStatement pstatement = this.getConnection().prepareStatement(sql);
            pstatement.setInt(1, id);
            ResultSet rs = pstatement.executeQuery();
            if (rs.next()) {
                artist = new Artists();
                artist.setArtistId(rs.getInt("artist_id"));
                artist.setName(rs.getString("name"));
                artist.setUserName(rs.getString("user_name"));
                artist.setImg(rs.getString("img"));
                artist.setEmail(rs.getString("email"));
                artist.setTrackTotal(rs.getInt("track_total"));
                artist.setAlbumTotal(rs.getInt("album_total"));
            }
        } catch (SQLException ex) {
            Logger.getLogger(ArtistDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return artist;
    }

    // Verifies login by checking email and password (returns limited artist info)
    public Artists getArtistLogin(String email, String password) {
        Artists artist = null;
        try {
            String sql = "SELECT artist_id, name, img, user_name FROM ARTISTS WHERE email= ? AND password = ?";
            PreparedStatement stm = this.getConnection().prepareStatement(sql);
            stm.setString(1, email);
            stm.setString(2, password);
            ResultSet rs = stm.executeQuery();
            if (rs.next()) {
                artist = new Artists();
                artist.setArtistId(rs.getInt("artist_id"));
                artist.setName(rs.getString("name"));
                artist.setImg(rs.getString("img"));
                artist.setUserName(rs.getString("user_name"));
            }
        } catch (Exception ex) {
            Logger.getLogger(ArtistDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return artist;
    }

    // Updates artist profile (avatar and name) by artist_id
    public boolean updateProfile(String avatarPath, String name, int artistId) throws SQLException {
        String sql = "UPDATE ARTISTS SET img = ?, name = ? WHERE artist_id = ?";
        try ( PreparedStatement ps = getConnection().prepareStatement(sql)) {
            ps.setString(1, avatarPath);
            ps.setString(2, name);
            ps.setInt(3, artistId);
            int affected = ps.executeUpdate();
            return affected > 0; // Return true if update successful
        }
    }

    // Retrieves full artist details by ID (different from getArtistById)
    public Artists getById(int id) {
        String query = "SELECT artist_id, img, name, email, password, user_name, track_total, album_total "
                + "FROM ARTISTS WHERE artist_id = ?";
        try ( ResultSet rs = this.executeSelectQuery(query, new Object[]{id})) {
            if (rs.next()) {
                return new Artists(
                        rs.getInt("artist_id"),
                        rs.getString("img"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("user_name"),
                        rs.getInt("track_total"),
                        rs.getInt("album_total")
                );
            }
        } catch (SQLException ex) {
            Logger.getLogger(AlbumDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return null;
    }

    // Counts total number of artists
    public int countItem() {
        try {
            String query = "SELECT COUNT(artist_id) AS numrow FROM ARTISTS";
            ResultSet rs = this.executeSelectQuery(query, null);
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException ex) {
            Logger.getLogger(ArtistDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return 0;
    }

    // Registers a new artist (auto-generates next artist_id and hashes password)
    public boolean register(Artists artist) {
        try {
            String getNextID = "SELECT ISNULL(MAX(artist_id), 0) + 1 FROM ARTISTS";
            PreparedStatement ps = this.getConnection().prepareStatement(getNextID);
            ResultSet rs = ps.executeQuery();
            int nextId = 1;
            if (rs.next()) {
                nextId = rs.getInt(1);
            }
            // Hash the password using MD5 before storing
            String hashPwd = HashPwdUtil.hashMd5(artist.getPassword());
            String sql = "INSERT INTO ARTISTS (artist_id, img, name, email, password, user_name) VALUES (?, ?, ?, ?, ?, ?)";
            Object[] params = {
                nextId,
                artist.getImg(),
                artist.getName(),
                artist.getEmail(),
                hashPwd,
                artist.getUserName()
            };
            int rows = this.executeQuery(sql, params);
            return rows > 0;
        } catch (SQLException ex) {
            Logger.getLogger(ArtistDAO.class.getName()).log(Level.SEVERE, null, ex);
        }
        return false;
    }

    // Retrieves artist by username and password (for login with username)
    public Artists getArtistByUsername(String username, String password) {
        String sql = "SELECT * FROM Artists WHERE user_name = ? AND password = ?";
        try ( PreparedStatement pstmt = this.getConnection().prepareStatement(sql)) {
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            try ( ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    Artists artist = new Artists();
                    artist.setArtistId(rs.getInt("artist_id"));
                    artist.setUserName(rs.getString("user_name"));
                    artist.setEmail(rs.getString("email"));
                    artist.setImg(rs.getString("img"));
                    artist.setName(rs.getString("name"));
                    artist.setTrackTotal(rs.getInt("track_total"));
                    return artist;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    // Attempts to get an artist by track_id (appears to be incorrect logic - ARTISTS table does not contain track_id directly)
    public Artists getArtistByTrackId(int trackId) {
        Artists artists = null;
        String sql = "SELECT * FROM ARTISTS WHERE track_id = ?";
        try {
            PreparedStatement pstmt = this.getConnection().prepareStatement(sql);
            pstmt.setInt(1, trackId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                // Note: The object 'artists' is never initialized (null pointer risk)
                artists.setUserName(rs.getString("username"));
                return artists;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return artists;
    }

    // Deletes an artist by artist_id
    public void deleteArtist(int artistId) {
        String sql = "DELETE FROM ARTISTS WHERE artist_id = ?";
        try {
            PreparedStatement ps = this.getConnection().prepareStatement(sql);
            ps.setInt(1, artistId);
            ps.executeUpdate();
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
    }

    // Verifies if an account can be deleted by checking hashed password existence
    public boolean checkForDeleteAccount(String password) {
        boolean check = false;
        String pass = util.HashPwdUtil.hashMd5(password);
        String sql = "SELECT * FROM ARTISTS WHERE password = ?";
        try {
            PreparedStatement ps = this.getConnection().prepareStatement(sql);
            ps.setString(1, pass);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                return check = true;
            }
        } catch (SQLException e) {
            // Exception silently ignored
        }
        return check;
    }
}
