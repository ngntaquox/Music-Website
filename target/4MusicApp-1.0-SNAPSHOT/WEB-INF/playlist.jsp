<%-- 
    Document   : playlist
    Created on : July 10, 2025, 11:19:45 AM
    Author     : Group 4 - SE1902
--%>
<%@page import="java.util.List"%>
<%@page import="model.Albums"%>
<%@page import="model.Tracks"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>${playlistName}</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/footer.css"/>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>
        <style>
            /* Page background and text color */
            body {
                font-family: 'Segoe UI', sans-serif;
                background: #0C1825;
                color: white;
            }

            /* Album cover and info section */
            .album-section {
                display: flex;
                align-items: center;
                gap: 30px;
            }
            .album-cover {
                width: 230px;
                height: 230px;
                border-radius: 6px;
                object-fit: cover;
                box-shadow: 0 4px 15px rgba(0, 0, 0, 0.6);
            }
            .album-info {
                display: flex;
                flex-direction: column;
                justify-content: center;
            }
            .album-type {
                font-size: 14px;
                color: #b3b3b3;
                text-transform: uppercase;
                margin-bottom: 10px;
            }

            /* Playlist and description styling */
            .album-name {
                font-size: 48px;
                font-weight: bold;
                margin-bottom: 10px;
            }
            .album-description {
                font-size: 16px;
                color: #ccc;
                font-style: italic;
                margin-top: 12px;
                animation: fadeIn 1s ease;
            }
            .album-meta {
                font-size: 14px;
                color: #999;
            }

            /* Animation effect for description */
            @keyframes fadeIn {
                from {
                    opacity: 0;
                    transform: translateY(5px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            /* Table style overrides to match dark theme */
            table, thead, tbody, tr, td, th {
                background-color: transparent !important;
                color: white;
            }
            table, th, td {
                border: none !important;
            }
            thead, tr {
                border-bottom: none !important;
            }
            .table td,
            .table th,
            .table thead,
            .table tbody,
            .table tr {
                color: white !important;
            }
        </style>

    </head>
    <%@include file="/WEB-INF/include/header.jsp"%> <!-- Include common header layout -->
    <body>
        <div class="container">

            <div class="main-content">
                <div class="container-fluid px-5">
                    <!-- Album section showing the image and playlist name -->
                    <div class="album-section">
                        <img src="${playlistImg}" alt="Album cover" class="album-cover" />
                        <div class="album-info">
                            <div class="album-type"></div> <!-- (Can be used to show 'Playlist' or 'Album') -->
                            <div class="album-name">${playlistName}</div> <!-- Playlist name -->
                        </div>
                    </div>
                </div>

                <div class="container-fluid px-5">
                    <!-- Display track list if available -->
                    <c:choose>
                        <c:when test="${empty listTrack}">
                            <!-- Show message if playlist is empty -->
                            <div class="text-center mt-5" style="color: blue">There aren't any tracks!!</div>
                        </c:when>
                        <c:otherwise>
                            <!-- Table showing each track's info -->
                            <table class="table table-hover text-white w-100" style="background-color: #0C1825;">
                                <thead>
                                    <tr>
                                        <th style="width: 10%;">#</th>
                                        <th style="width: 30%;">Title</th>
                                        <th style="width: 20%;">Album</th>
                                        <th style="width: 20%">Artist</th>
                                        <th style="width: 10%;">Date added</th>
                                        <th style="width: 10%;">Duration</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="a" items="${listTrack}" varStatus="loop">
                                        <tr 
                                            data-name="${fn:escapeXml(a.name)}"
                                            data-img="${fn:escapeXml(a.img)}"
                                            data-artist="${fn:escapeXml(a.album.artist.name)}"
                                            data-id="${a.trackId}"
                                            data-file-path="${a.filePath}"
                                            data-track-id="${a.trackId}"
                                            onclick="handleClick(this)"
                                            style="cursor: pointer;">
                                            <!-- Track number and metadata -->
                                            <td style="color: white;">${loop.index + 1}</td>
                                            <td style="color: white;" class="fw-semibold">${a.name}</td>
                                            <td style="color: white;">${a.album.name}</td>
                                            <td style="color: white;">${a.artist.name}</td>
                                            <td style="color: white;">${a.uploadDate}</td>
                                            <td style="color: white;">${a.duration}</td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                            <form id="rightContentForm" method="post" action="right" style="display: none;">
                                <input type="hidden" name="name" id="trackName" />
                                <input type="hidden" name="img" id="trackImg" />
                                <input type="hidden" name="artist" id="trackArtist" />
                                <input type="hidden" name="redirectUrl" id="redirectUrl" />
                            </form>
                        </c:otherwise>
                    </c:choose>
                </div>

                <!-- Right-click context menu with delete option -->
                <div id="contextMenu" class="context-menu"style="
                     position: absolute;
                     display: none;
                     background: #333;
                     padding: 5px;
                     border-radius: 4px;
                     z-index: 9999;">
                    <button id="deleteButton" class="btn btn-danger btn-sm">Delete</button>
                </div>

                <!-- Hidden form for deleting a track -->
                <form id="deleteForm" method="get" action="playlist" style="display: none;">
                    <input type="hidden" name="view" value="deleteTrack">
                    <input type="hidden" name="trackId" id="deleteTrackId">
                    <input type="hidden" name="id" value="${id}">
                </form>

                <script>
                    // Randomly select a description and inject it into the UI
                    const descriptions = [
                        "A place for music lover ♫┟(＾0＾)┛",
                        "More than an album ノ(・ω・*)ノ",
                        "Check what makes it topped-chart ⁪(‾.‾“)┐",
                        "Hello heaven (*｡・︿・)｡♫",
                        "Vibe and repeat ノ(*・ーー・*)ノ",
                        "Stay slay (ノ^^）ノ"
                    ];
                    const descEl = document.getElementById("album-description");
                    const randomIndex = Math.floor(Math.random() * descriptions.length);
                    descEl.innerText = descriptions[randomIndex];

                    // Send selected track info to "right" endpoint to update right panel
                    function submitRightContent(name, img, artist, trackId) {
                        const formData = new URLSearchParams();
                        formData.append("name", name);
                        formData.append("img", img);
                        formData.append("artist", artist);
                        formData.append("trackId", trackId);

                        fetch("right", {
                            method: "POST",
                            headers: {
                                "Content-Type": "application/x-www-form-urlencoded"
                            },
                            body: formData.toString()
                        })
                                .then(response => response.text())
                                .then(html => {
                                    document.querySelector(".right-content").innerHTML = html;
                                })
                                .catch(error => console.error("Lỗi:", error));
                    }
                </script>
                <script>
                    const contextMenu = document.getElementById('contextMenu');
                    const deleteButton = document.getElementById('deleteButton');
                    let currentTrackId = null;

                    // Show context menu on right-click on a track row
                    document.querySelectorAll('tbody tr').forEach(row => {
                        row.addEventListener('contextmenu', function (e) {
                            e.preventDefault();
                            const trackId = this.getAttribute('data-track-id');
                            currentTrackId = trackId;
                            contextMenu.style.display = 'block';
                            contextMenu.style.left = e.pageX + 'px';
                            contextMenu.style.top = e.pageY + 'px';
                        });
                    });

                    // Hide context menu when clicking outside
                    document.addEventListener('click', function () {
                        contextMenu.style.display = 'none';
                    });

                    // Handle delete button click
                    deleteButton.addEventListener('click', function () {
                        if (currentTrackId) {
                            document.getElementById('deleteTrackId').value = currentTrackId;
                            document.getElementById('deleteForm').submit();
                        }
                    });
                    const loggedUserId = '<c:out value="${sessionScope.userId}" default=""/>';
                    const userType = '<c:out value="${sessionScope.userType}" default="guest"/>';
                    const role = '<c:out value="${sessionScope.role}" default="guest"/>';

                    window.loggedUserId = loggedUserId;
                    window.userType = userType;

                    const allTracksData = [];
                    <%
                        // Build JS array of tracks for audio player
                        List<model.Tracks> tracksForJs = (List<model.Tracks>) request.getAttribute("displayList");
                        if (tracksForJs != null && !tracksForJs.isEmpty()) {
                            for (model.Tracks tr : tracksForJs) {
                                System.out.println("DEBUG SERVER: tracksForJs (displayList) is NOT null or empty in main.jsp! Size: " + tracksForJs.size());
                                String jsAlbumImagePath = tr.getImg();
                                if (jsAlbumImagePath == null || jsAlbumImagePath.isEmpty()) {
                                    jsAlbumImagePath = request.getContextPath() + "/images/default-album.png";
                                }
                                String jsTrackAudioSource = tr.getFilePath();
                    %>
                    allTracksData.push({
                        trackId: <%= tr.getTrackId()%>,
                        name: '<%= tr.getName()%>',
                        artist: '<%= tr.getArtist() != null ? tr.getArtist().getName() : "Unknown Artist"%>',
                        source: '<%= jsTrackAudioSource%>',
                        img: '<%= jsAlbumImagePath%>'
                    });
                    <%
                            }
                        } else {
                            System.out.println("DEBUG SERVER: tracksForJs (displayList) IS null or empty in main.jsp!");
                        }
                    %>

                    window.allTracks = allTracksData;

                    document.addEventListener('DOMContentLoaded', () => {
                        document.querySelectorAll('.track-item').forEach(item =>
                            item.addEventListener('click', () => handleClick(item))
                        );


                        document.querySelectorAll('.trending-item').forEach(item =>
                            item.addEventListener('click', () => handleClick(item))
                        );
                        attachCommentFormHandler();
                        bindEditButtons();
                        bindDeleteButtons();
                        bindCancelEditButton();
                    });

                    // When a track is clicked, play and show details
                    function handleClick(el) {
                        const trackId = el.dataset.id;
                        const name = el.dataset.name;
                        const artist = el.dataset.artist;
                        const img = el.dataset.img;
                        const file = el.dataset.filePath;
                        playTrackAndDisplay(Number(trackId), name, artist, file, img);
                    }

                    // Public function for audio player to play selected track
                    window.playTrackAndDisplay = function (trackId, trackName, artistName, trackSource, albumImg) {
                        console.log(`playTrackAndDisplay được gọi cho Track ID: ${trackId}`);
                        // Find the song's position in the allTracks list
                        const foundIndex = allTracks.findIndex(t => t.trackId === trackId);
                        console.log("allTracks:", allTracks);
                        console.log("foundIndex trong allTracks:", foundIndex);

                        if (foundIndex !== -1) {
                            // If found, update currentTrackIndex and current playlist
                            currentPlaylist = isShuffling ? [...shuffledTracks] : [...allTracks];
                            console.log("currentPlaylist sau khi cập nhật (có/không shuffle):", currentPlaylist);

                            // If on shuffle, need to find the position of this song in shuffledTracks
                            if (isShuffling) {
                                currentTrackIndex = currentPlaylist.findIndex(t => t.trackId === trackId);
                                console.log("Đang shuffle. currentTrackIndex trong shuffledTracks:", currentTrackIndex);
                            } else {
                                currentTrackIndex = foundIndex;
                                console.log("Không shuffle. currentTrackIndex trong allTracks:", currentTrackIndex);
                            }
                            playTrack(currentTrackIndex); // Play Track
                        } else {
                            console.warn("Bài hát được phát không có trong allTracks. Không thể thiết lập playlist cho Next/Prev.");
                            // If the song is not in allTracks (e.g. play a single track from somewhere)
                            // Update the info and play, but do not set currentTrackIndex for next/prev
                            songTitleDisplay.textContent = trackName;
                            artistNameDisplay.textContent = artistName;
                            playerCoverImage.src = albumImg;
                            audioPlayer.src = trackSource;
                            audioPlayer.play();
                            playPauseIcon.src = CONTEXT_PATH + '/img/pause.png';
                            currentTrackIndex = -1; // Set to -1 to signal not in playlist
                            currentPlaylist = []; // Delete current playlist
                        }
                    };

                    // Attach handler to comment form submit
                    function attachCommentFormHandler() {
                        const form = document.getElementById('commentForm');
                        if (!form)
                            return;
                        form.removeEventListener('submit', onCommentSubmit);
                        form.addEventListener('submit', onCommentSubmit);

                        function onCommentSubmit(e) {
                            e.preventDefault();
                            const action = document.getElementById('commentAction').value;
                            const commentId = document.getElementById('commentIdForEdit').value;
                            const trackId = document.getElementById('currentTrackId').value;
                            const content = document.getElementById('commentContent').value.trim();
                            if (!trackId || !content)
                                return alert('Vui lòng nhập nội dung.');

                            const params = new URLSearchParams({trackId, commentContent: content, action});
                            if (action === 'edit')
                                params.append('commentId', commentId);

                            fetch('comments', {
                                method: 'POST',
                                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                                body: params.toString()
                            })
                                    .then(r => r.json())
                                    .then(data => {
                                        if (data.status === 'success') {
                                            renderComments(data.comments);
                                            resetCommentForm();
                                            bindEditButtons();
                                            bindDeleteButtons();
                                            bindCancelEditButton();
                                        } else {
                                            alert('Lỗi: ' + data.message);
                                        }
                                    })
                                    .catch(err => {
                                        console.error(err);
                                        alert('Lỗi gửi bình luận.');
                                    });
                        }
                    }

                    // Render comments list dynamically
                    function renderComments(comments) {
                        const container = document.getElementById('commentsContainer');
                        container.innerHTML = '';
                        if (!comments || comments.length === 0) {
                            container.innerHTML = '<p class="text-muted" id="noCommentsMessage">Chưa có bình luận nào.</p>';
                            return;
                        }
                        comments.forEach(cm => container.append(createCommentElement(cm)));
                        bindEditButtons();
                        bindDeleteButtons();
                        bindCancelEditButton();
                    }

                    // Create a DOM element for each comment
                    function createCommentElement(comment) {
                        const wrapper = document.createElement('div');
                        wrapper.className = 'mb-2 border-bottom pb-1 comment-item';
                        wrapper.dataset.commentId = comment.commentId;

                        const header = document.createElement('div');
                        const author = document.createElement('strong');
                        author.textContent = comment.user?.name || comment.artist?.name || 'Unknown';
                                const date = document.createElement('small');
                        date.className = 'text-muted';
                        date.textContent = ' [' + new Date(comment.createdAt).toLocaleString('vi-VN') + ']';

                        header.append(author, date);

                        const isUserComment = comment.user && userType === 'user' &&
                                String(loggedUserId) === String(comment.user.userId);
                        const isArtistComment = comment.artist && userType === 'artist' &&
                                String(loggedUserId) === String(comment.artist.artistId);
                        const isAdmin = role === 'admin';

                        // ✅ Chỉ chủ bình luận (user/artist) mới thấy nút Sửa
                        if (isUserComment || isArtistComment) {
                            const editBtn = document.createElement('button');
                            editBtn.type = 'button';
                            editBtn.className = 'btn btn-primary btn-sm ms-2 edit-comment-btn';
                            editBtn.textContent = 'Sửa';
                            editBtn.dataset.commentId = comment.commentId;
                            editBtn.dataset.commentContent = comment.content;
                            header.append(editBtn);
                        }

                        // ✅ Chủ bình luận hoặc admin đều thấy nút Xóa
                        if (isUserComment || isArtistComment || isAdmin) {
                            const delBtn = document.createElement('button');
                            delBtn.type = 'button';
                            delBtn.className = 'btn btn-link btn-sm p-0 ms-1 delete-comment-btn';
                            delBtn.style.color = '#dc3545';
                            delBtn.textContent = 'Xóa';
                            header.append(delBtn);
                        }

                        const contentDiv = document.createElement('div');
                        contentDiv.className = 'comment-content-text';
                        contentDiv.textContent = comment.content;

                        wrapper.append(header, contentDiv);
                        return wrapper;
                    }


                    function bindEditButtons() {
                        document.querySelectorAll('.edit-comment-btn').forEach(btn => {
                            btn.onclick = () => startEditComment(
                                        btn.dataset.commentId,
                                        btn.dataset.commentContent
                                        );
                        });
                    }

                    function bindDeleteButtons() {
                        document.querySelectorAll('.delete-comment-btn').forEach(btn => {
                            btn.onclick = () => {
                                if (!confirm('Bạn có chắc chắn muốn xóa?'))
                                    return;
                                const commentId = btn.closest('.comment-item').dataset.commentId;
                                const trackId = document.getElementById('currentTrackId').value;

                                fetch('comments', {
                                    method: 'POST',
                                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                                    body: new URLSearchParams({
                                        action: 'delete',
                                        commentId,
                                        trackId
                                    })
                                })
                                        .then(r => r.json())
                                        .then(data => {
                                            if (data.status === 'success') {
                                                renderComments(data.comments);
                                            } else {
                                                alert('Lỗi khi xóa: ' + data.message);
                                            }
                                        })
                                        .catch(err => {
                                            console.error(err);
                                            alert('Lỗi xóa bình luận.');
                                        });
                            };
                        });
                    }

                    function bindCancelEditButton() {
                        const cancelBtn = document.getElementById('cancelEditBtn');
                        if (cancelBtn) {
                            cancelBtn.onclick = resetCommentForm;
                        }
                    }

                    function startEditComment(id, content) {
                        document.getElementById('commentContent').value = content;
                        document.getElementById('commentAction').value = 'edit';
                        document.getElementById('commentIdForEdit').value = id;
                        document.getElementById('submitCommentBtn').innerText = 'Cập nhật';
                        document.getElementById('cancelEditBtn').style.display = 'inline-block';
                    }

                    function resetCommentForm() {
                        document.getElementById('commentContent').value = '';
                        document.getElementById('commentAction').value = 'add';
                        document.getElementById('commentIdForEdit').value = '';
                        document.getElementById('submitCommentBtn').innerText = 'Gửi';
                        document.getElementById('cancelEditBtn').style.display = 'none';
                    }

                    document.addEventListener('DOMContentLoaded', () => {
                        // Submit a rating for a track (only for users, not artists)
                        window.submitRating = function (value) {
                            if (userType === 'artist') {
                                alert("Xin lỗi, nghệ sĩ không được phép đánh giá.");
                                return;
                            }

                            const form = document.getElementById("ratingForm");
                            const formData = new URLSearchParams(new FormData(form));

                            fetch("rate", {
                                method: "POST",
                                headers: {
                                    "Content-Type": "application/x-www-form-urlencoded"
                                },
                                body: formData.toString()
                            })
                                    .then(() => {

                                        // Cập nhật lại rightContent sau khi đánh giá
                                        submitRightContent(
                                                document.getElementById("currentTrackNameInput").value,
                                                document.getElementById("trackImgInput").value,
                                                document.getElementById("currentTrackArtistInput").value,
                                                document.getElementById("currentTrackId").value
                                                );
                                    })
                                    .catch(err => {
                                        console.error("Lỗi khi gửi đánh giá:", err);
                                        alert("Đã xảy ra lỗi khi gửi đánh giá.");
                                    });
                        }
                    });

                </script>

            </div>
            <%@include file="/WEB-INF/include/rightcontent.jsp"%> <!-- Right side content -->


        </div>
        <!-- Include the footer with player -->
    </body>
    <%@include file="/WEB-INF/include/footer.jsp"%> <!-- Footer with audio player -->
</html>
