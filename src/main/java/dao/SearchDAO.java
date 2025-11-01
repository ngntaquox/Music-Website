/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import db.DBContext;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.SearchResult;

/**
 * DAO class responsible for performing search-related database operations.
 * Supports searching across artists, albums, and tracks, and returns paginated
 * results.
 *
 * Author: Group 4
 */
public class SearchDAO extends DBContext {

    /**
     * Searches for artists, albums, and tracks based on a given keyword, with
     * pagination support.
     *
     * @param keyword The search keyword entered by the user.
     * @param page The page number for pagination.
     * @return A list of SearchResult objects containing matched records from
     * different entities.
     */
    public List<SearchResult> searchAll(String keyword, int page) {
        List<SearchResult> list = new ArrayList<>();
        int pageSize = 10;  // Number of items per page
        int offset = (page - 1) * pageSize;  // Offset for SQL pagination

        // Unified SQL query that searches across artists, albums, and tracks using UNION ALL
        String sql = " SELECT * FROM (\n"
                + "    SELECT 'artist' AS type, artist_id AS id, name, img, NULL AS album_id, NULL AS artist_name, NULL AS file_path\n"
                + "    FROM ARTISTS \n"
                + "    WHERE CAST(name AS VARCHAR(MAX)) COLLATE Latin1_General_CI_AI LIKE ? \n"
                + "\n"
                + "    UNION ALL\n"
                + "\n"
                + "    SELECT 'album' AS type, album_id AS id, name, img, NULL AS album_id, NULL AS artist_name, NULL AS file_path \n"
                + "    FROM ALBUMS \n"
                + "    WHERE CAST(name AS VARCHAR(MAX)) COLLATE Latin1_General_CI_AI LIKE ? \n"
                + "\n"
                + "    UNION ALL\n"
                + "\n"
                + "    SELECT 'track' AS type, t.track_id AS id, t.name, t.img, \n"
                + "           t.album_id, \n"
                + "           a.name AS artist_name, \n"
                + "           t.file_path\n"
                + "    FROM TRACKS t \n"
                + "    LEFT JOIN ALBUMS al ON t.album_id = al.album_id \n"
                + "    LEFT JOIN ARTISTS a \n"
                + "        ON (al.artist_id IS NOT NULL AND a.artist_id = al.artist_id)\n"
                + "        OR (al.artist_id IS NULL AND a.artist_id = t.artist_id)\n"
                + "    WHERE CAST(t.name AS VARCHAR(MAX)) COLLATE Latin1_General_CI_AI LIKE ? \n"
                + ") AS results \n"
                + "ORDER BY name OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";  // Pagination using OFFSET-FETCH

        try {
            // Execute the query with keyword and pagination parameters
            ResultSet rs = this.executeSelectQuery(sql, new Object[]{
                "%" + keyword + "%", // for artist name
                "%" + keyword + "%", // for album name
                "%" + keyword + "%", // for track name
                offset,
                pageSize
            });

            // Process the result set and map each row to a SearchResult object
            while (rs.next()) {
                SearchResult s = new SearchResult();
                s.setType(rs.getString("type"));
                s.setId(rs.getInt("id"));
                s.setName(rs.getString("name"));
                s.setImg(rs.getString("img"));
                s.setAlbumId(rs.getObject("album_id") != null ? rs.getInt("album_id") : null);
                s.setArtistName(rs.getString("artist_name"));
                s.setFilePath(rs.getString("file_path"));
                list.add(s);
            }
        } catch (SQLException e) {
            e.printStackTrace();  // Log any SQL exceptions
        }

        return list;
    }

    /**
     * Counts the total number of search results for a given keyword across all
     * entities.
     *
     * @param keyword The search keyword.
     * @return The total number of matched records.
     */
    public int countSearchResults(String keyword) {
        // SQL query that counts all matches across artists, albums, and tracks
        String sql = ""
                + "SELECT COUNT(*) AS total FROM ("
                + "  SELECT name FROM ARTISTS WHERE name COLLATE SQL_Latin1_General_CP1_CI_AS LIKE ? "
                + "  UNION ALL "
                + "  SELECT name FROM ALBUMS WHERE name COLLATE SQL_Latin1_General_CP1_CI_AS LIKE ? "
                + "  UNION ALL "
                + "  SELECT name FROM TRACKS WHERE name COLLATE SQL_Latin1_General_CP1_CI_AS LIKE ? "
                + ") AS all_results";

        try {
            // Execute count query
            ResultSet rs = this.executeSelectQuery(sql, new Object[]{
                "%" + keyword + "%",
                "%" + keyword + "%",
                "%" + keyword + "%"
            });

            if (rs.next()) {
                return rs.getInt("total");  // Return the total count
            }
        } catch (SQLException e) {
            e.printStackTrace();  // Log exceptions
        }

        return 0;  // Return 0 in case of error or no results
    }

}
