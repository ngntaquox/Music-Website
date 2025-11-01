package controller;

import dao.HistoryDAO;
import dao.TrackDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.logging.Level;
import java.util.logging.Logger;
import model.Artists;
import model.Tracks;
import model.Users;

/**
 * The PlayServlet handles music playback requests.
 *
 * Main responsibilities: - Authenticates the user (either normal user or
 * artist) via session. - Retrieves the track information by track ID. - Adds a
 * playback entry to the user's or artist's listening history. - Forwards the
 * track data to `play.jsp` for display and playback.
 *
 * If the user is not logged in or if the track ID is invalid or not found, the
 * servlet will redirect the user to the login page or main page with
 * appropriate error messages.
 *
 * This servlet ensures that each playback is logged, enabling features like
 * playback history, recommendations, or statistics for future enhancements.
 */
@WebServlet(name = "PlayServlet", urlPatterns = {"/play"})
public class PlayServlet extends HttpServlet {

    // Declare DAO instances for history and track operations
    private HistoryDAO historyDAO;
    private TrackDAO trackDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        // Initialize DAOs only once when the servlet is first created
        this.historyDAO = new HistoryDAO();
        this.trackDAO = new TrackDAO();
    }

    /**
     * Handles GET requests: display track details and save play history.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Check if user is logged in
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Get the current logged-in user and their role
        Object currentLogged = session.getAttribute("loggedUser");
        String loggedInRole = (String) session.getAttribute("userType");

        int userIdToSave = 0;
        int artistIdToSave = 0;

        // Identify whether the user is a regular user or an artist
        if (currentLogged != null && loggedInRole != null) {
            if ("user".equals(loggedInRole)) {
                Users currentUser = (Users) currentLogged;
                userIdToSave = currentUser.getUserId();
            } else if ("artist".equals(loggedInRole)) {
                Artists currentUser = (Artists) currentLogged;
                artistIdToSave = currentUser.getArtistId();
            } else {
                // Invalid or unknown role — redirect to login or error page
                System.err.println("ERROR: Invalid user role in session.");
                response.sendRedirect("login.jsp");
                return;
            }
        } else {
            System.out.println("User not logged in or missing role.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Parse the track ID from the request
        String trackIdStr = request.getParameter("id");
        int trackId = -1;

        if (trackIdStr == null || trackIdStr.isEmpty()) {
            Logger.getLogger(PlayServlet.class.getName()).log(Level.WARNING, "Track ID missing in request.");
            response.sendRedirect(request.getContextPath() + "/main.jsp?error=noTrackId");
            return;
        }

        try {
            trackId = Integer.parseInt(trackIdStr);
        } catch (NumberFormatException e) {
            Logger.getLogger(PlayServlet.class.getName()).log(Level.WARNING, "Invalid Track ID format: " + trackIdStr, e);
            response.sendRedirect(request.getContextPath() + "/main.jsp?error=invalidTrackId");
            return;
        }

        // Debug log
        System.out.println("DEBUG: userIdToSave = " + userIdToSave);
        System.out.println("DEBUG: artistIdToSave = " + artistIdToSave);
        System.out.println("DEBUG: trackId = " + trackId);

        // --- Save listening history ---
        if (trackId > 0 && (userIdToSave > 0 || artistIdToSave > 0)) {
            try {
                boolean added = historyDAO.addHistory(userIdToSave, trackId, artistIdToSave);
                if (added && userIdToSave > 0) {
                    System.out.println("History: Added track " + trackId + " to user " + userIdToSave + "'s history.");
                } else if (added && artistIdToSave > 0) {
                    System.out.println("History: Added track " + trackId + " to artist " + artistIdToSave + "'s history.");
                } else {
                    System.out.println("History: Could not add track to history. Possibly already exists or DB error.");
                    request.setAttribute("historyError", "Could not update listening history.");
                }
            } catch (Exception e) {
                Logger.getLogger(PlayServlet.class.getName()).log(Level.SEVERE, "Error saving history for track: " + trackId, e);
                request.setAttribute("historyError", "An error occurred while saving listening history.");
            }
        } else {
            System.out.println("History: Missing valid Track ID or User/Artist ID.");
        }

        // --- Retrieve track and forward to player page ---
        Tracks track = trackDAO.getTrackById(trackId);
        if (track != null) {
            request.setAttribute("currentTrack", track);
            request.getRequestDispatcher("play.jsp").forward(request, response);
        } else {
            Logger.getLogger(PlayServlet.class.getName()).log(Level.WARNING, "Track not found with ID: " + trackId);
            response.sendRedirect(request.getContextPath() + "/main.jsp?error=trackNotFound");
        }
    }

    /**
     * Handles POST requests. Calls doGet() as logic is the same.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }

    /**
     * Returns a short description of the servlet.
     */
    @Override
    public String getServletInfo() {
        return "Handles track playback and play history saving.";
    }
}
