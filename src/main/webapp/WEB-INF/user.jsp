<%-- 
    Document   : list
    Created on : May 26, 2025, 8:32:21 AM
    Author     : Group 4 - SE1902
--%>

<%@page import="model.Playlists"%>
<%@page import="dao.PlaylistDAO"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@page import="java.util.List"%>
<%@page import="model.Tracks"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8" />
        <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
        <title>Artist Page</title>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" />
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/footer.css"/>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    </head>
    <style>
        /* styles.css */

        /* --- Reset một chút cơ bản --- */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        h2 {
            color: white;
        }

        /* --- Banner --- */
        .artist-banner {
            position: relative;
            height: 300px;
            /* bạn muốn cao bao nhiêu */
            color: #fff;
            display: flex;
            align-items: flex-end;
            padding: 20px;
        }

        .artist-banner .overlay {
            position: absolute;
            inset: 0;
            background: rgba(0, 0, 0, 0.5);
            /* lớp đen mờ để chữ nổi bật */
        }

        .banner-content {
            position: relative;
            /* để nằm trên overlay */
            z-index: 1;
        }

        .verified {
            display: inline-block;
            background: rgba(255, 255, 255, 0.2);
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 0.9rem;
            margin-bottom: 8px;
        }

        .artist-name {
            font-size: 3rem;
            margin: 4px 0;
        }

        .monthly-listeners {
            font-size: 1rem;
            opacity: 0.8;
        }

        div.button-add {
            padding-top: 2%;
            margin-right: 5%;
            margin-bottom: -1%
        }

        /* --- Popular Tracks --- */
        .popular-tracks {
            margin: 40px auto;
            padding: 0 20px;
        }

        .popular-tracks h2 {
            font-size: 1.5rem;
            margin-bottom: 16px;
            color: white;
        }

        .popular-tracks table {
            width: 100%;
            border-collapse: collapse;
        }

        .popular-tracks th,
        .popular-tracks td {
            text-align: left;
            padding: 8px 12px;
            border-bottom: 1px solid #ddd;
            color: white;
        }

        .popular-tracks th {
            font-weight: 600;
            color: #555;
        }


        .album-carousel {
            overflow-x: auto;
            white-space: nowrap;
            scrollbar-width: none;     /* Firefox */
            -ms-overflow-style: none;  /* IE 10+ */
            scroll-behavior: smooth;
            cursor: grab;              /* con trỏ tay */
        }
        .album-carousel::-webkit-scrollbar {
            display: none;             /* Chrome/Safari */
        }
        .album-carousel.grabbing {
            cursor: grabbing;          /* khi kéo */
        }
        .album-carousel .card {
            display: inline-block;
            margin-right: 1rem;
            width: 180px;
            max-width: 180px;
            overflow: hidden;
        }
        .album-carousel .card img {
            object-fit: cover;
            height: 180px;
        }

        .card-title {
            font-size: 0.9rem;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }



    </style>
    <%@include file="/WEB-INF/include/header.jsp"%>

    <body class="bg-dark">

        <!-- Banner -->
        <div class="artist-banner d-flex align-items-end"
             style="background-image: url('${banner}'); background-size: cover; background-position: center; height: 300px;">
            <div class="container banner-content text-white pb-4">
                <!--Cho nay viet lai theo EL, nhan request de ghi tien nghe si-->
                <h1 class="display-4 fw-bold d-inline-block bg-dark bg-opacity-50 text-white px-3 py-2 rounded">
                    ${user}
                </h1>

            </div>
        </div>

        <!-- Create Button nằm giữa banner và tracks -->
        <c:if test="${ sessionScope.role != 'admin'}">

            <div class="button-add d-flex justify-content-end align-items-center pe-4">
                <form method="get">
                    <button type="submit" name="view" value="create"
                            class="btn btn-success bi bi-plus-circle text-white">
                        New Playlist
                    </button>
                </form>
            </div>
        </c:if>

        <c:if test="${ sessionScope.role != 'admin'}">
            <!-- Discography / Albums -->
            <section class="discography pb-5">
                <div class="container">
                    <h2 class="h4 mb-3">${user}'s Playlist</h2>
                    <div class="album-carousel" id="albumCarousel">
                        <!-- Album card -->
                        <c:choose>
                            <c:when test="${empty playlist}">
                                <h2 style="color:white">No playlist here</h2>>
                            </c:when>
                            <c:otherwise>
                                <%
                                    PlaylistDAO pldao = new PlaylistDAO();
                                    List<Playlists> playlist = (List) request.getAttribute("playlist");
                                    int i = 0;
                                %>
                                <c:forEach var="al" items="${playlist}">
                                    <% String img = pldao.getImgForPlaylist(playlist.get(i).getPlaylistId());
                                        if (img == null) {
                                            img = "https://i.pinimg.com/736x/54/e9/28/54e9283bb59edaf78386c09ced71ec8f.jpg";
                                        }
                                        i++;
                                    %>
                                    <div class="card text-white bg-dark playlist-card" data-playlist-id="${al.playlistId}">
                                        <a href="<%=request.getContextPath()%>/playlist?id=${al.playlistId}">
                                            <img src="<%=img%>" class="card-img-top" alt="${al.name}">
                                        </a>                                    
                                        <div class="card-body p-2">
                                            <h6 class="card-title mb-1">${al.name}</h6>
                                        </div>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>


                        <!-- Thêm các card khác tương tự… -->
                    </div>
                </div>

            </section>
        </c:if> 
        <div style="height: 100px;"></div>

        <!-- context menu -->
        <div id="contextMenu" class="context-menu" style="
             position: absolute;
             background: #333;
             padding: 5px;
             border-radius: 4px;
             z-index: 9999;
             display: none;
             flex-direction: column;
             gap: 5px; /* tạo khoảng cách giữa các nút */
             ">
            <button id="editPlaylistBtn" class="btn btn-sm btn-primary">Edit Playlist</button>
            <button id="deletePlaylistBtn" class="btn btn-danger btn-sm">Delete Playlist</button>
        </div>

        <!-- hidden form -->
        <form id="deletePlaylistForm" method="get" action="user" style="display: none;">
            <input type="hidden" name="view" value="delete">
            <input type="hidden" name="playlistId" id="playlistIdInput">
        </form>
        <form id="editPlaylistForm" method="get" action="user" style="display: none;">
            <input type="hidden" name="view" value="edit">
            <input type="hidden" name="playlistId" id="editPlaylistIdInput">
        </form>

        <!-- JavaScript để enable drag-to-scroll -->
        <script>
            const carousel = document.getElementById('albumCarousel');
            let isDown = false, startX, scrollLeft;

            carousel.addEventListener('mousedown', e => {
                isDown = true;
                carousel.classList.add('grabbing');
                startX = e.pageX - carousel.offsetLeft;
                scrollLeft = carousel.scrollLeft;
            });
            carousel.addEventListener('mouseleave', () => {
                isDown = false;
                carousel.classList.remove('grabbing');
            });
            carousel.addEventListener('mouseup', () => {
                isDown = false;
                carousel.classList.remove('grabbing');
            });
            carousel.addEventListener('mousemove', e => {
                if (!isDown)
                    return;
                e.preventDefault();
                const x = e.pageX - carousel.offsetLeft;
                const walk = (x - startX) * 1.5;
                carousel.scrollLeft = scrollLeft - walk;
            });
        </script>
        <script>
            const contextMenu = document.getElementById('contextMenu');
            const editBtn = document.getElementById('editPlaylistBtn');
            const deleteBtn = document.getElementById('deletePlaylistBtn');
            const deleteForm = document.getElementById('deletePlaylistForm');
            const editForm = document.getElementById('editPlaylistForm');
            const playlistIdInput = document.getElementById('playlistIdInput');
            const editPlaylistInput = document.getElementById('editPlaylistIdInput');
            let currentPlaylistId = null;

            // Bắt chuột phải
            document.querySelectorAll('.playlist-card').forEach(card => {
                card.addEventListener('contextmenu', e => {
                    e.preventDefault();
                    currentPlaylistId = card.getAttribute('data-playlist-id');
                    // show menu
                    contextMenu.style.top = e.pageY + 'px';
                    contextMenu.style.left = e.pageX + 'px';
                    contextMenu.style.display = 'block';
                });
            });

            // Click ngoài ẩn menu
            document.addEventListener('click', () => {
                contextMenu.style.display = 'none';
            });

            // Xử lý Edit
            editBtn.addEventListener('click', () => {
                if (currentPlaylistId) {
                    editPlaylistInput.value = currentPlaylistId;
                    editForm.submit();
                }
            });

            // Xử lý Delete
            deleteBtn.addEventListener('click', () => {
                if (currentPlaylistId) {
                    playlistIdInput.value = currentPlaylistId;
                    deleteForm.submit();
                }
            });
        </script>


    </body>
    <%@include file="/WEB-INF/include/footer.jsp"%>
</html>
