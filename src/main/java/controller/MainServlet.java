/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.List;
import model.Albums;
import dao.AlbumDAO;
import dao.ArtistDAO;
import dao.TrackDAO;
import model.Artists;
import model.Tracks;

/**
 * MainServlet is responsible for loading data to display on the homepage. It
 * fetches albums, artists, trending tracks, and other relevant data, and
 * forwards them to the main.jsp view.
 *
 * Author: Group 4
 */
@WebServlet(name = "MainServlet", urlPatterns = {"/main"})
public class MainServlet extends HttpServlet {

    /**
     * Handles GET requests to the /main URL. Retrieves album, artist, and track
     * data from the database using DAOs, stores the data as request attributes,
     * and forwards the request to main.jsp.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Fetch all albums from the database
        AlbumDAO dao = new AlbumDAO();
        List<Albums> list = dao.getAll();
        request.setAttribute("albumList", list);

        // Get the 10 most recently added albums
        List<Albums> latest = dao.getTop10Latest();
        request.setAttribute("Top10Lastest", latest);

        // Get all artists and total number of artist pages for pagination
        ArtistDAO artistdao = new ArtistDAO();
        int totalPages = artistdao.countItem();
        request.setAttribute("totalPages", totalPages);

        List<Artists> artists = artistdao.getAll();
        request.setAttribute("artists", artists);

        // Fetch top 5 trending tracks
        TrackDAO trackDao = new TrackDAO();
        List<Tracks> tracks = trackDao.getTop5TrendingTrack();
        request.setAttribute("tracks", tracks);

        // Fetch all tracks
        List<Tracks> allTrack = trackDao.getAll();
        request.setAttribute("allTrack", allTrack);

        // Debugging purpose: print size of all tracks
        System.out.println("kich thuoc " + allTrack.size());

        // Forward the request to main.jsp for rendering
        request.getRequestDispatcher("/WEB-INF/main.jsp").forward(request, response);
    }

    /**
     * Handles POST requests to the /main URL. Redirects the user to the
     * /display page.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("display");
    }

}
