/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.AlbumDAO;   // DAO for album data
import dao.ArtistDAO;  // DAO for artist data
import dao.TrackDAO;   // DAO for track data
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.PaginationUtil; // Utility class for pagination

/**
 *
 * @author Group 4
 */
@WebServlet(name = "ShowAllSerVlet", urlPatterns = {"/showall"}) // Registering servlet with /showall URL
public class ShowAllSerVlet extends HttpServlet {

    /**
     * Sample default method to output simple HTML, currently unused.
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try ( PrintWriter out = response.getWriter()) {
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet ShowAllSerVlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet ShowAllSerVlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    /**
     * Handles HTTP GET requests to display all albums, artists, or tracks, with
     * optional pagination.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

//        // Optional: Check login session before displaying content
//        HttpSession session = request.getSession(false);
//        if (session == null || session.getAttribute("loggedUser") == null) {
//            response.sendRedirect(request.getContextPath() + "/login");
//            return;
//        }
        String type = request.getParameter("type");   // Type of data to display: album, artist, track, latest
        String title = request.getParameter("title"); // Custom title for the page (optional)

        AlbumDAO albumDAO = new AlbumDAO();
        ArtistDAO artistDAO = new ArtistDAO();
        TrackDAO trackDAO = new TrackDAO();
        Object data = null; // Will hold the list of results

        int totalItems = 0; // Total number of items for pagination
        int totalPages = 1; // Default to 1 page

        // Get current page number from request
        String pageParam = request.getParameter("page");
        int page = 1;
        if (pageParam != null) {
            try {
                page = Integer.parseInt(pageParam);
            } catch (NumberFormatException e) {
                page = 1; // Fallback if parsing fails
            }
        }

        // Switch based on "type" parameter to load correct dataset
        switch (type) {
            case "album":
                totalItems = albumDAO.countItem(); // Total albums
                totalPages = (int) Math.ceil((double) totalItems / PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE);
                if (page < 1) {
                    page = 1;
                }
                if (page > totalPages) {
                    page = totalPages;
                }
                data = albumDAO.getAll(page); // Get paginated album list
                break;

            case "latest":
                data = albumDAO.getTop10Latest(); // Get 10 most recent albums
                break;

            case "artist":
                totalItems = artistDAO.countItem(); // Total artists
                totalPages = (int) Math.ceil((double) totalItems / PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE);
                if (page < 1) {
                    page = 1;
                }
                if (page > totalPages) {
                    page = totalPages;
                }
                data = artistDAO.getAll(page); // Get paginated artist list
                break;

            case "track":
                totalItems = trackDAO.countItem(); // Total tracks
                totalPages = (int) Math.ceil((double) totalItems / PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE);
                if (page < 1) {
                    page = 1;
                }
                if (page > totalPages) {
                    page = totalPages;
                }
                data = trackDAO.getAll(page); // Get paginated track list
                break;

            default:
                data = null; // If "type" is invalid or missing
        }

        // Set data attributes to pass to JSP
        request.setAttribute("type", type);
        request.setAttribute("title", title);
        request.setAttribute("list", data);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);

        // Forward to the JSP page to display the data
        request.getRequestDispatcher("/WEB-INF/ShowAll.jsp").forward(request, response);
    }

    /**
     * Handles HTTP POST requests. Currently just forwards to the same JSP
     * without doing any logic.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/ShowAll.jsp").forward(request, response);
    }

    /**
     * Returns a short description of this servlet.
     */
    @Override
    public String getServletInfo() {
        return "Short description"; // Default servlet description
    }// </editor-fold>

}
