<%-- 
    Document   : AlbumList
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%@page import="java.util.List"%>
<%@page import="model.Playlists"%>
<%@page import="dao.PlaylistTracksDAO"%>
<%@page import="dao.TrackDAO"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
    <head>
        <title>Thêm bài hát vào Playlist</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css"/>
        <style>
            body {
                color: #f8f9fa; /* Đặt màu chữ mặc định là trắng cho nền tối */
            }
            .form-label {
                color: #adb5bd; /* Màu chữ cho nhãn rõ ràng hơn trên nền tối */
            }
        </style>
    </head>
    <body class="bg-dark d-flex align-items-center justify-content-center min-vh-100">
        <%
            TrackDAO trdao = new TrackDAO();
            int trackId = Integer.parseInt(request.getParameter("trackId"));
            String trackName = trdao.getTrackById(trackId).getName();
        %>

        <div class="card bg-secondary text-white p-4 shadow-lg" style="width: 25rem;">
            <h2 class="card-title text-center mb-4">Thêm "<%=trackName%>" vào Playlist</h2>
            <form method="post" action="playlist">
                <input type="hidden" name="trackId" value="${param.trackId}"/>
                <div class="mb-3">
                    <c:choose>
                        <c:when test="${empty listPlaylist}">
                            This track is on all playlist D:
                        </c:when>
                        <c:otherwise>
                            <label for="playlistSelect" class="form-label">Chọn Playlist:</label>
                            <select class="form-select bg-dark text-white border-secondary" id="playlistSelect" name="playlistId">
                                <c:forEach var="pl" items="${listPlaylist}">
                                    <option value="${pl.playlistId}"> ${pl.name} </option>
                                </c:forEach>
                            </select>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="d-flex justify-content-between mt-4">
                    <button type="button" class="btn btn-outline-light" onclick="history.back()">Quay lại</button>
                    <c:if test="${not empty listPlaylist}">
                        <button type="submit" name="action" value="add" class="btn btn-primary">Lưu</button>
                    </c:if>

                </div>
            </form>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>