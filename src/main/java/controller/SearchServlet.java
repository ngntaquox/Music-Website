/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.SearchDAO; // DAO for handling search logic
import dao.TrackDAO;  // DAO for handling track data
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import model.SearchResult; // Model representing search results
import model.Tracks;       // Model representing a track
import util.PaginationUtil; // Utility class for pagination handling

/**
 *
 * @author Group 4
 */
@WebServlet(name = "SearchServlet", urlPatterns = {"/search"}) // Registering servlet with URL pattern "/search"
public class SearchServlet extends HttpServlet {

    /**
     * Processes requests for both HTTP GET and POST methods. This method is
     * currently just outputting a sample HTML response.
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try ( PrintWriter out = response.getWriter()) {
            // Sample HTML response (can be removed if not needed)
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet SearchServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet SearchServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP GET method. Executes the search logic, including
     * pagination and forwarding results to JSP.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String keyword = request.getParameter("query"); // Get the search keyword from request

        if (keyword != null && !keyword.trim().isEmpty()) {
            keyword = keyword.trim(); // Trim leading/trailing spaces
            SearchDAO dao = new SearchDAO(); // Create DAO instance for search

            // Get the page number from the request parameter
            String pageParam = request.getParameter("page");
            int page = 1; // Default page = 1
            try {
                if (pageParam != null) {
                    page = Integer.parseInt(pageParam); // Parse page number if exists
                }
            } catch (NumberFormatException e) {
                page = 1; // Fallback if parsing fails
            }

            // Count total number of matching search results
            int totalResults = dao.countSearchResults(keyword);

            // Calculate total number of pages needed
            int totalPages = (int) Math.ceil((double) totalResults / PaginationUtil.NUMBER_OF_ITEMS_PER_PAGE);

            // Clamp the page value within valid bounds
            if (page < 1) {
                page = 1;
            }
            if (page > totalPages) {
                page = totalPages;
            }

            // Fetch results for the current page
            List<SearchResult> list = dao.searchAll(keyword, page);
            System.out.println("Hello"); // Debug message

            // Fetch all tracks (possibly for matching or display purposes)
            TrackDAO trackDao = new TrackDAO();
            List<Tracks> allTrack = trackDao.getAll();

            // Set data to be passed to the JSP
            request.setAttribute("allTrack", allTrack);
            request.setAttribute("results", list); // Search result list
            request.setAttribute("keyword", keyword); // Original search keyword
            request.setAttribute("currentPage", page); // Current page number
            request.setAttribute("totalPages", totalPages); // Total number of pages
        }

        // Always forward to the result JSP, even if the keyword is empty
        request.getRequestDispatcher("/WEB-INF/SearchDisplay.jsp").forward(request, response);
    }

    /**
     * Handles the HTTP POST method. Currently forwards to `processRequest()`
     * which just returns a sample HTML page.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response); // Reuses sample response logic
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description"; // Default servlet description (can be customized)
    }// </editor-fold>

}
