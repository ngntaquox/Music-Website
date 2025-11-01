/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.RatingDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import static java.lang.System.out;
import model.Users;

/**
 * RateServlet handles the rating of a track by a user. When a user rates a
 * track, the rating is stored or updated in the database. This servlet handles
 * POST requests sent via AJAX or a form submission.
 *
 * Author: Group 4
 */
@WebServlet(name = "RateServlet", urlPatterns = {"/rate"})
public class RateServlet extends HttpServlet {

    /**
     * Default request processor – not used for actual logic but included by
     * template.
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Returns a basic HTML page as a placeholder (not used in practice).
        response.setContentType("text/html;charset=UTF-8");
        try ( PrintWriter out = response.getWriter()) {
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet RateServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet RateServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    /**
     * Handles GET requests – not used in rating flow. Can be used for debugging
     * or testing purposes.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response); // just returns the default HTML page
    }

    /**
     * Handles POST requests to submit or update a track rating. Retrieves the
     * track ID and rating from the request, and the logged-in user from
     * session. Passes the information to the DAO to insert/update in the
     * database.
     *
     * Expected POST parameters: - trackId: the ID of the track to be rated -
     * rating: the rating value (usually from 1 to 5)
     *
     * Session attributes: - loggedUser: the currently logged-in user
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        // Get the track ID from the form
        int trackId = Integer.parseInt(request.getParameter("trackId"));

        // Get the logged-in user from the session
        Users user = (Users) request.getSession().getAttribute("loggedUser");
        int userId = user.getUserId();
        System.out.println("User ID: " + userId);

        // Get the rating value from the form
        int rating = Integer.parseInt(request.getParameter("rating"));

        // Call DAO to insert or update the rating
        RatingDAO rate = new RatingDAO();
        rate.upsertRating(userId, trackId, rating);

        // Respond with HTTP 200 OK (used for AJAX response)
        response.setStatus(HttpServletResponse.SC_OK);
    }

    /**
     * Returns a short description of the servlet.
     */
    @Override
    public String getServletInfo() {
        return "Handles user ratings for tracks (insert or update rating)";
    }
}
