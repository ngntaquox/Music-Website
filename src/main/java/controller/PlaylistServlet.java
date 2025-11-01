// Define the package and import necessary classes for servlet, DAO, and model handling.
package controller;

import dao.PlaylistDAO;
import dao.PlaylistTracksDAO;
import dao.TrackDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.List;
import model.PlaylistTracks;
import model.Playlists;
import model.Tracks;
import model.Users;

/**
 *
 * @author Group 4
 */
/**
 * PlaylistServlet handles operations related to user playlists.
 *
 * It allows logged-in users to: - View their playlists and the tracks inside. -
 * Add or remove tracks from their playlists. - Interact with JSP pages to
 * perform these actions.
 *
 * Access is restricted to the playlist owner.
 */
@WebServlet(name = "PlaylistServlet", urlPatterns = {"/playlist"})
public class PlaylistServlet extends HttpServlet {

    // This method is usually auto-generated and unused in practice.
    // It returns a sample HTML response.
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try ( PrintWriter out = response.getWriter()) {
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet PlaylistServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet PlaylistServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    /**
     * Handles GET requests for viewing, adding, or deleting tracks from
     * playlists.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Initialize DAOs for playlist, playlist-track, and track access
        PlaylistTracksDAO pltrdao = new PlaylistTracksDAO();
        PlaylistDAO pldao = new PlaylistDAO();
        TrackDAO trdao = new TrackDAO();

        // Retrieve session and check if user is logged in
        HttpSession session = request.getSession(false);
        Users user = (session != null) ? (Users) session.getAttribute("loggedUser") : null;
        if (user == null) {
            response.sendRedirect("login"); // redirect if not logged in
            return;
        }
        int id = user.getUserId();

        String view = request.getParameter("view");
        String plId = request.getParameter("id");

        // ======= CASE 1: Default view or view=list -> Show playlist contents =======
        if (view == null || view.isBlank() || view.equals("list")) {
            int playlistId;
            try {
                // Check ownership of the playlist
                if (id != pldao.userOfPlaylist(Integer.parseInt(plId))) {
                    response.sendRedirect("user?view=list"); // redirect if not owner
                    return;
                } else {
                    playlistId = Integer.parseInt(plId);
                }
            } catch (NumberFormatException ex) {
                response.sendRedirect("user?view=list");
                return;
            }

            // Retrieve all tracks in the playlist
            List<Tracks> listTrack = pltrdao.getAllTrackInPlaylist(playlistId);
            List<Tracks> displayList = trdao.getAll(); // all available tracks

            // Set playlist info for display
            String playlistImg = pldao.getImgForPlaylist(playlistId);
            String playlistName = pldao.getPlaylistName(playlistId);
            if (playlistImg == null) {
                playlistImg = "https://i.pinimg.com/736x/54/e9/28/54e9283bb59edaf78386c09ced71ec8f.jpg";
            }

            // Forward to playlist.jsp to render the page
            request.setAttribute("listTrack", listTrack);
            request.setAttribute("displayList", displayList);
            request.setAttribute("playlistImg", playlistImg);
            request.setAttribute("playlistName", playlistName);
            request.setAttribute("id", plId);
            request.getRequestDispatcher("/WEB-INF/playlist.jsp").forward(request, response);
        } // ======= CASE 2: view=addTrack -> Show add-track popup UI =======
        else if (view.equals("addTrack")) {
            int trackId = Integer.parseInt(request.getParameter("trackId"));
            List<Playlists> list = pldao.getPlaylistForAdd(id, trackId); // playlists where this track can be added

            request.setAttribute("listPlaylist", list);
            request.setAttribute("id", id);
            request.getRequestDispatcher("/WEB-INF/upload/uploadPlaylistTrack.jsp").forward(request, response);
        } // ======= CASE 3: view=deleteTrack -> Show confirmation to delete a track =======
        else if (view.equals("deleteTrack")) {
            int playlistId;
            try {
                if (id != pldao.userOfPlaylist(Integer.parseInt(plId))) {
                    response.sendRedirect("user?view=list");
                    return;
                } else {
                    playlistId = Integer.parseInt(plId);
                }
            } catch (NumberFormatException ex) {
                response.sendRedirect("user?view=list");
                return;
            }

            // Validate trackId and ownership again
            String trId = request.getParameter("trackId");
            int trackId;
            try {
                trackId = Integer.parseInt(trId);
            } catch (NumberFormatException ex) {
                response.sendRedirect("user?view=list");
                return;
            }

            if (!pltrdao.ifTrackInPlaylist(trackId, playlistId) || id != pldao.userOfPlaylist(playlistId)) {
                response.sendRedirect("user?view=list");
                return;
            }

            // Set info for confirmation page
            String trackName = trdao.getTrackById(trackId).getName();
            String playlistName = pldao.getPlaylistName(playlistId);
            request.setAttribute("trackName", trackName);
            request.setAttribute("playlistName", playlistName);
            request.getRequestDispatcher("/WEB-INF/delete/deletePlaylistTrack.jsp").forward(request, response);
        } // ======= CASE 4: Invalid view -> redirect to user playlist list =======
        else {
            response.sendRedirect("user?view=list");
        }
    }

    /**
     * Handles POST requests to perform actions on playlists. - action=add: Adds
     * a track to a playlist. - action=delete: Removes a track from a playlist.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        PlaylistTracksDAO ptdao = new PlaylistTracksDAO();
        int playlistId = Integer.parseInt(request.getParameter("playlistId"));

        // Add track to playlist
        if (action.equals("add")) {
            int trackId = Integer.parseInt(request.getParameter("trackId"));
            ptdao.addTrackInPlaylist(trackId, playlistId);
        } // Delete track from playlist
        else if (action.equals("delete")) {
            int trackId = Integer.parseInt(request.getParameter("trackId"));
            ptdao.deleteTrackFromPlaylist(trackId, playlistId);
        }

        // Redirect to updated playlist view
        response.sendRedirect(request.getContextPath() + "/playlist?id=" + playlistId);
    }

    @Override
    public String getServletInfo() {
        return "Handles playlist track operations like add/view/delete for logged-in users.";
    }
}
