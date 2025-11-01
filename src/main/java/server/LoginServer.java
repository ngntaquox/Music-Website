/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package server;

import dao.ArtistDAO;
import dao.UserDAO;
import model.Artists;
import model.Users;

/**
 *
 * @author Nguyen Viet Dan Quynh - CE191634
 */
public class LoginServer {

    private final UserDAO userDAO;
    private final ArtistDAO artistDAO;

    public LoginServer() {
        this.userDAO = new UserDAO();
        this.artistDAO = new ArtistDAO();
    }

    /**
     * Xác thực người dùng (có thể là User hoặc Artist).
     *
     * @param username Tên đăng nhập.
     * @param password Mật khẩu.
     * @return Một đối tượng User hoặc Artist nếu thành công, null nếu thất bại.
     */
    public Object authenticate(String username, String password) {
        // 1. Cố gắng xác thực với bảng Users
        Users user = userDAO.getUserByUsername(username, password);
        if (user != null) {
            return user; // Đăng nhập thành công với vai trò User
        }

        // 2. Nếu không tìm thấy, cố gắng xác thực với bảng Artists
        Artists artist = artistDAO.getArtistByUsername(username, password);
        if (artist != null) {
            return artist; // Đăng nhập thành công với vai trò Artist
        }

        // 3. Nếu không tìm thấy ở cả hai bảng
        return null; // Đăng nhập thất bại
    }
}
