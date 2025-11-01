/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.ArtistDAO;
import dao.UserDAO;
import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.net.URLEncoder;
import java.util.List;
import model.Artists;
import model.Users;
import util.AWSUtil;

/**
 * @author Group 4
 */
@WebServlet(name = "DeleteAccountServlet", urlPatterns = {"/delete-account"})
public class DeleteAccountServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        ArtistDAO artist = new ArtistDAO();
        UserDAO user = new UserDAO();
        List<Artists> alist = artist.getAll();
        List<Users> ulist = user.getAll();
        String artistId = request.getParameter("");
        request.setAttribute("artistList", alist);
        request.setAttribute("userList", ulist);
        request.getRequestDispatcher("/WEB-INF/admin/admin.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        ArtistDAO artist = new ArtistDAO();
        UserDAO user = new UserDAO();
        AWSUtil s3 = new AWSUtil();
        String pass = request.getParameter("password");
        String userType = (String) session.getAttribute("userType");
        String name = (String) session.getAttribute("name");
        String roleUser = (String) session.getAttribute("roleUser");
        String role = (String) session.getAttribute("role");
        String artistId = request.getParameter("artistId");
        String userId = request.getParameter("userId");
        System.out.println("lllllll:  " + role);
        int id = (int) session.getAttribute("userId");
        System.out.println(id);
        String username = (String) session.getAttribute("userName");
        String folderImg = "img/" + userType + "/" + username.toUpperCase().replaceAll("\\s+", "") + "/";
        String folderMp3 = "msmp3/" + username + "/";
        if ("artist".equals(userType)) {
            if (artist.checkForDeleteAccount(pass)) {
                s3.deleteFolder(folderImg);
                s3.deleteFolder(folderMp3);
                artist.deleteArtist(id);
                if (session != null) {
                    session.invalidate();
                }
                response.sendRedirect("main");
            } else {
                // build URL quay về trang gọi modal (lấy từ header "Referer")
                String referer = request.getHeader("Referer");
                // chuyển về kèm 2 param: openModal=true và deleteError
                String redirectUrl = referer
                        + (referer.contains("?") ? "&" : "?")
                        + "openModal=true"
                        + "&deleteError=" + URLEncoder.encode("Password is not correct!", "UTF-8");
                response.sendRedirect(redirectUrl);
                return;
            }
        } else if ("user".equals(userType)) {

            if ("admin".equals(role)) {
                if (artistId != null) {
                    int aid = Integer.parseInt(artistId);
                    ArtistDAO artistDao = new ArtistDAO();
                    Artists art = artistDao.getArtistById(aid);

//                    String userName = request.getParameter("userName");
                    String folderIA = "img/artist" + "/" + art.getUserName().toUpperCase().replaceAll("\\s+", "") + "/";
                    String folderMA = "msmp3/" + art.getUserName() + "/";
                    s3.deleteFolder(folderIA);
                    s3.deleteFolder(folderMA);
                    artist.deleteArtist(aid);
                    response.sendRedirect("main");
                } else if (userId != null) {
                    int uid = Integer.parseInt(userId);
                    UserDAO userDao = new UserDAO();
                    Users userDelete = userDao.getUserById(uid);
//                    String userName = request.getParameter("userName");
                    String folderIA = "img/user" + "/" + userDelete.getUserName().toUpperCase().replaceAll("\\s+", "") + "/";
                    s3.deleteFolder(folderIA);
                    user.deleteUser(uid);
                    response.sendRedirect("main");
                }
            } else if (user.checkForDeleteAccount(pass)) {
                s3.deleteFolder(folderImg);
                user.deleteUser(id);
                if (session != null) {
                    session.invalidate();
                }
                response.sendRedirect("main");
            } else {
                // build URL quay về trang gọi modal (lấy từ header "Referer")
                String referer = request.getHeader("Referer");
                // chuyển về kèm 2 param: openModal=true và deleteError
                String redirectUrl = referer
                        + (referer.contains("?") ? "&" : "?")
                        + "openModal=true"
                        + "&deleteError=" + URLEncoder.encode("Password is not correct!", "UTF-8");
                response.sendRedirect(redirectUrl);
                return;
            }
        }
    }

}
