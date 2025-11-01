package controller;

import dao.HistoryDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

import model.History;
import model.Users;
import model.Artists;

/**
 * @author Group 4
 */
@WebServlet(name = "HistoryServlet", urlPatterns = {"/history"})
public class HistoryServlet extends HttpServlet {

    // Logger for this class
    private static final Logger LOGGER = Logger.getLogger(HistoryServlet.class.getName());

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try ( PrintWriter out = response.getWriter()) {
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet HistoryServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet HistoryServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false); // Get existing session, don't create new one

        // 1. Check login status
        if (session == null || session.getAttribute("loggedUser") == null) {
            LOGGER.log(Level.INFO, "Not logged in. Redirecting to main page.");
            response.sendRedirect(request.getContextPath() + "/main");
            return;
        }

        // Retrieve logged user and role from session
        Object currentLogged = session.getAttribute("loggedUser");
        String loggedInRole = (String) session.getAttribute("userType");

        List<History> userHistory = null;
        HistoryDAO historyDAO = new HistoryDAO(); // Create DAO instance

        int userIdToQuery = 0;
        int artistIdToQuery = 0;

        // 2. Determine role and corresponding ID
        if (currentLogged != null && loggedInRole != null) {
            if ("user".equals(loggedInRole)) {
                Users currentUser = (Users) currentLogged;
                userIdToQuery = currentUser.getUserId();
                LOGGER.log(Level.INFO, "Logged in as User with ID: {0}", userIdToQuery);
            } else if ("artist".equals(loggedInRole)) {
                Artists currentArtist = (Artists) currentLogged;
                artistIdToQuery = currentArtist.getArtistId();
                LOGGER.log(Level.INFO, "Logged in as Artist with ID: {0}", artistIdToQuery);
            } else {
                // Unknown or invalid role
                LOGGER.log(Level.WARNING, "Invalid user role in session: {0}", loggedInRole);
                response.sendRedirect(request.getContextPath() + "/main");
                return;
            }
        } else {
            // No valid login info in session
            LOGGER.log(Level.WARNING, "No login information found in session.");
            response.sendRedirect(request.getContextPath() + "/main");
            return;
        }

        // 3. Call DAO method with both IDs
        userHistory = historyDAO.getDetailedHistory(userIdToQuery, artistIdToQuery);
        LOGGER.log(Level.INFO, "Retrieved {0} history records.", userHistory != null ? userHistory.size() : 0);

        // 4. Set history list as request attribute for JSP access
        if (userHistory != null) {
            request.setAttribute("userHistory", userHistory);
        } else {
            request.setAttribute("userHistory", new ArrayList<History>()); // Prevent null in JSP
        }

        // 5. Forward to JSP to display history
        LOGGER.log(Level.INFO, "Forwarding to history.jsp.");
        request.getRequestDispatcher("/WEB-INF/history.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response); // Not used here, fallback method
    }

    @Override
    public String getServletInfo() {
        return "Servlet for displaying user/artist history";
    }
}
