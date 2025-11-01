<%-- 
    Document   : AlbumList
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%@page import="model.Albums"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="model.Artists" %>

<style>
    body {
        background-color: black;
    }
    h2 {
        font-size: 25px;
        color: white;
    }
    .album-scroll-container {
        position: relative;
        padding: 10px 0;
        margin-top: 60px;
    }
    .scroll-btn {
        position: absolute;
        top: 50%;
        transform: translateY(-50%);
        z-index: 10;
        background-color: rgba(0, 0, 0, 0.6);
        color: white;
        border: none;
        font-size: 20px;
        padding: 10px;
        cursor: pointer;
        border-radius: 50%;
    }
    .scroll-btn.left {
        left: 10px;
    }
    .scroll-btn.right {
        right: 10px;
    }
    .scrollable-row {
        display: flex;
        overflow-x: auto;
        overflow-y: hidden;
        white-space: nowrap;
        width: 100%;
        gap: 1rem;
        padding: 0 3rem;
        scroll-behavior: smooth;
    }
    .scrollable-row::-webkit-scrollbar {
        display: none;
    }
    .album-card {
        width: 140px;
        color: #000;
        border: none;
        border-radius: 12px;
        transition: transform 0.3s;
        flex: 0 0 auto;
    }
    .album-card {
        background-color: transparent; /* Card không nền, nếu muốn có thể đổi thành màu nền tổng thể */
        border: none; /* Xóa viền nếu có */
        box-shadow: none; /* Xóa bóng nếu có */
        color: white; /* Cho chữ dễ đọc nếu nền tối */
    }

    .album-img {
        background-color: transparent; /* Xóa nền sau hình */
        border-radius: 12px; /* Tuỳ chọn: bo góc hình */
        width: 140px;
        height: 140px;
        object-fit: cover; /* Đảm bảo ảnh không méo */
    }

    .card-title {
        font-size: 0.9rem;
        white-space: nowrap;
        overflow: hidden;
        text-overflow: ellipsis;
    }
</style>

<!-- Begin page content -->
<div class="container-fluid mt-4">
    <h2>🎧 Not Just Albums 💥</h2>
    <small style="color: white">🌌 Beyond genre. Beyond format. Just pure vibe. 🎶</small>

    <!-- Scroll Section 1 -->
    <div class="album-scroll-container position-relative my-4">
        <button onclick="scrollLeftBtn('albumScroll1')" class="scroll-btn left">&lt;</button>
        <div id="albumScroll1" class="scrollable-row">
            <%
                List<Albums> albums = (List<Albums>) request.getAttribute("albumList");
                if (albums != null && !albums.isEmpty()) {
                    for (Albums album : albums) {
            %>
            <a href="<%= request.getContextPath()%>/display?id=<%= album.getAlbumId()%>" style="text-decoration: none;">
                <div class="card album-card text-center p-2">
                    <img src="<%= album.getImg() != null && !album.getImg().isEmpty()
                            ? album.getImg()
                            : "https://via.placeholder.com/140x140.png?text=Album"%>"
                         class="album-img mx-auto mb-2"
                         alt="Album image">
                    <h6 class="card-title mb-1"><%= album.getName()%></h6>
                    <small class="text-muted text-truncate d-block"><%= album.getArtist().getName()%></small>
                </div>
            </a>
            <%
                }
            } else {
            %>
            <p class="text-white">Không có album nào để hiển thị.</p>
            <% } %>
        </div>
        <button onclick="scrollRightBtn('albumScroll1')" class="scroll-btn right">&gt;</button>
    </div>

    <!-- Scroll Section 2 -->
    <h2>Born late but still slay 👑</h2>
    <small style="color: white">🌌 Top 10 newest albums 🎶</small>

    <div class="album-scroll-container position-relative my-4">
        <button onclick="scrollLeftBtn('albumScroll2')" class="scroll-btn left">&lt;</button>
        <div id="albumScroll2" class="scrollable-row">
            <%
                List<Albums> top10 = (List<Albums>) request.getAttribute("Top10Lastest");
                if (top10 != null && !top10.isEmpty()) {
                    for (Albums album : top10) {
            %>
            <a href="<%= request.getContextPath()%>/display?id=<%= album.getAlbumId()%>" style="text-decoration: none;">
                <div class="card album-card text-center p-2">
                    <img src="<%= album.getImg() != null && !album.getImg().isEmpty()
                            ? album.getImg()
                            : "https://via.placeholder.com/140x140.png?text=Album"%>"
                         class="album-img mx-auto mb-2"
                         alt="Album image">
                    <h6 class="fw-bold text-truncate mb-1"><%= album.getName()%></h6>
                    <small class="text-muted text-truncate d-block"><%= album.getArtist().getName()%></small>
                </div>
            </a>
            <%
                }
            } else {
            %>
            <p class="text-white">Không có album nào để hiển thị.</p>
            <% }%>
        </div>
        <button onclick="scrollRightBtn('albumScroll2')" class="scroll-btn right">&gt;</button>
    </div>
</div>

<!-- JS Scroll Functions -->
<script>
    function scrollLeftBtn(id) {
        const el = document.getElementById(id);
        el.scrollBy({left: -300, behavior: 'smooth'});
    }
    function scrollRightBtn(id) {
        const el = document.getElementById(id);
        el.scrollBy({left: 300, behavior: 'smooth'});
    }
</script>

