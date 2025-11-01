/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.PlaylistDAO;
import dao.UserDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.List;
import model.Artists;
import model.Playlists;
import model.Users;

/**
 * @author Group 4
 */
@WebServlet(name = "UserServlet", urlPatterns = {"/user"})
public class UserServlet extends HttpServlet {

    /**
     * Processes requests for both HTTP <code>GET</code> and <code>POST</code>
     * methods.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try ( PrintWriter out = response.getWriter()) {
            /* TODO output your page here. You may use following sample code. */
            out.println("<!DOCTYPE html>");
            out.println("<html>");
            out.println("<head>");
            out.println("<title>Servlet UserServlet</title>");
            out.println("</head>");
            out.println("<body>");
            out.println("<h1>Servlet UserServlet at " + request.getContextPath() + "</h1>");
            out.println("</body>");
            out.println("</html>");
        }
    }

    // <editor-fold defaultstate="collapsed" desc="HttpServlet methods. Click on the + sign on the left to edit the code.">
    /**
     * Handles the HTTP <code>GET</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        UserDAO userdao = new UserDAO();
        PlaylistDAO pldao = new PlaylistDAO();

        // 1. Kiểm tra session
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 2. Lấy Users: từ param 'id' nếu có, ngược lại từ session
        String idParam = request.getParameter("id");
        Users user;
        if (idParam != null) {
            int id = Integer.parseInt(idParam);
            user = userdao.getUserById(id);
            if (user == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
        } else {
            user = (Users) session.getAttribute("loggedUser");
        }

        String view = request.getParameter("view");
        int id = user.getUserId();
        if (view == null || view.isBlank() || view.equals("list")) {
            String banner = userdao.getUserById(id).getImg();
            String username = userdao.getUserById(id).getName();

            if (banner == null || banner.isBlank()) {
                banner = "https://i1.sndcdn.com/avatars-000046205437-k8y3m7-t240x240.jpg";
            }
            List<Playlists> playlist = pldao.getAllPlaylistOfUser(id);

            request.setAttribute("banner", banner);
            request.setAttribute("user", username);
            request.setAttribute("playlist", playlist);
            request.setAttribute("id", id);
            request.getRequestDispatcher("/WEB-INF/user.jsp").forward(request, response);
        } else if (view.equals("create")) {
            request.setAttribute("id", id);
            request.getRequestDispatcher("/WEB-INF/upload/uploadPlaylist.jsp").forward(request, response);
        } else if (view.equals("delete")) {
            int playlistId;
            try {
                playlistId = Integer.parseInt(request.getParameter("playlistId"));
            } catch (NumberFormatException ex) {
                response.sendRedirect("user?view=list");
                return;
            }
            // Kiem tra co dung chu cua playlist khong
            if (id != pldao.userOfPlaylist(playlistId)) {
                response.sendRedirect("user?view=list");
                return;
            }
            request.setAttribute("id", id);
            request.getRequestDispatcher("/WEB-INF/delete/deletePlaylist.jsp").forward(request, response);
        } else if (view.equals("edit")) {
            int playlistId;
            try {
                playlistId = Integer.parseInt(request.getParameter("playlistId"));
            } catch (NumberFormatException ex) {
                response.sendRedirect("user?view=list");
                return;
            }
            // Kiem tra co dung user cua playlist khong
            if (id != pldao.userOfPlaylist(playlistId)) {
                response.sendRedirect("user?view=list");
                return;
            }
            request.setAttribute("id", id);
            request.getRequestDispatcher("/WEB-INF/edit/editPlaylist.jsp").forward(request, response);
        } else {
            response.sendRedirect("user"); // hoặc trang thông báo
            return;
        }
    }

    /**
     * Handles the HTTP <code>POST</code> method.
     *
     * @param request servlet request
     * @param response servlet response
     * @throws ServletException if a servlet-specific error occurs
     * @throws IOException if an I/O error occurs
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        HttpSession session = request.getSession(false);
        int userId = ((Users) session.getAttribute("loggedUser")).getUserId();

        PlaylistDAO pldao = new PlaylistDAO();

        if (action == null) {
            response.sendRedirect("user?view=list");
            return;
        } else if ("add".equals(action)) {
            String playlist = request.getParameter("playlist");
            if (playlist != null && !playlist.isBlank()) {
                pldao.addPlaylistForUser(userId, playlist);
            } else {
                request.setAttribute("error", "Tên playlist không được để trống!");
                request.getRequestDispatcher("/WEB-INF/upload/uploadPlaylist.jsp").forward(request, response);
                return;
            }
        } else if (action.equals("delete")) {
            int playlistId = Integer.parseInt(request.getParameter("playlistId"));
            pldao.deletePlaylist(playlistId);
        } else if (action.equals("edit")) {
            int playlistId = Integer.parseInt(request.getParameter("playlistId"));
            String playlistName = request.getParameter("playlistName").trim();
            if (playlistName != null && !playlistName.isBlank()) {
                pldao.editPlaylist(playlistId, playlistName);
            } else {
                request.setAttribute("error", "Tên playlist không được để trống!");
                request.getRequestDispatcher("/WEB-INF/edit/editPlaylist.jsp").forward(request, response);
                return;
            }
        }
        response.sendRedirect("user?view=list");
    }

    /**
     * Returns a short description of the servlet.
     *
     * @return a String containing servlet description
     */
    @Override
    public String getServletInfo() {
        return "Short description";
    }// </editor-fold>

}
