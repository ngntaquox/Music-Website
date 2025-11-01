<%-- 
    Document   : display
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<%@page import="java.util.List"%>
<%@page import="model.Albums"%>
<%@page import="model.Tracks"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<%
    // Retrieve album object passed from servlet
    Albums album = (Albums) request.getAttribute("albumForDisplay");
%>

<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <%-- Set page title dynamically based on album name --%>
        <title><%= album.getName()%></title>

        <%-- Include Bootstrap and Bootstrap Icons from CDN --%>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

        <%-- Custom footer and header styles --%>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/footer.css"/>
        <link rel="stylesheet" href="<%=request.getContextPath()%>/asset/css/header.css"/>
    </head>

    <style>
        /* Set general page styling */
        body {
            font-family: 'Segoe UI', sans-serif;
            background: #0C1825;
            color: white;
        }

        /* Layout for the album section */
        .album-section {
            display: flex;
            align-items: center;
            gap: 30px;
        }

        /* Styling for the album cover image */
        .album-cover {
            width: 230px;
            height: 230px;
            border-radius: 6px;
            object-fit: cover;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.6);
        }

        /* Album info block (right side of image) */
        .album-info {
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        /* Text: album type (e.g., single, EP, album) */
        .album-type {
            font-size: 14px;
            color: #b3b3b3;
            text-transform: uppercase;
            margin-bottom: 10px;
        }

        /* Text: album name (large) */
        .album-name {
            font-size: 48px;
            font-weight: bold;
            margin-bottom: 10px;
        }

        /* Album description below name */
        .album-description {
            font-size: 16px;
            color: #ccc;
            font-style: italic;
            margin-top: 12px;
            animation: fadeIn 1s ease;
        }

        /* Additional metadata like release date or artist */
        .album-meta {
            font-size: 14px;
            color: #999;
        }

        /* Fade-in animation for album description */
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

        /* Override default Bootstrap table colors */
        table, thead, tbody, tr, td, th {
            background-color: transparent !important;
            color: white;
        }

        /* Remove default table borders */
        table, th, td {
            border: none !important;
        }

        /* Avoid border on table header rows */
        thead, tr {
            border-bottom: none !important;
        }

        /* Force white text in table elements */
        .table td,
        .table th,
        .table thead,
        .table tbody,
        .table tr {
            color: white !important;
        }

        /* Override muted text color to be white */
        .text-muted {
            color: white !important;
        }
    </style>

    <body>
        <%-- Include shared header layout (e.g. navbar) --%>
        <%@include file="/WEB-INF/include/header.jsp"%>

        <div class="container">
            <div class="main-content">

                <%-- Album information section (cover image, title, artist info) --%>
                <div class="container-fluid px-5">
                    <div class="album-section">
                        <%-- Fallback image if album has no image --%>
                        <img src="${not empty albumForDisplay.img ? albumForDisplay.img : 'https://via.placeholder.com/230x230.png?text=Album'}"
                             alt="Album cover" class="album-cover" />

                        <div class="album-info">
                            <div class="album-type">Album</div>
                            <div class="album-name">${albumForDisplay.name}</div>
                            <div class="album-description" id="album-description">~ Vibes incoming ~</div>

                            <%-- Artist name and number of tracks --%>
                            <div class="album-meta mt-2">
                                👤 ${albumForDisplay.artist.name} &nbsp; • &nbsp; 🎵 ${fn:length(displayList)} tracks
                            </div>
                        </div>
                    </div>
                </div>

                <%-- Track list section --%>
                <div class="container-fluid px-5">
                    <c:choose>

                        <%-- If no tracks available in album --%>
                        <c:when test="${empty displayList}">
                            <div class="text-center mt-5" style="color: blue">
                                There aren't any tracks!!
                            </div>
                        </c:when>

                        <%-- If tracks exist, display them in a table --%>
                        <c:otherwise>
                            <table class="table table-hover text-white w-100" style="background-color: #0C1825;">
                                <thead>
                                    <tr>
                                        <th style="width: 10%;">#</th>
                                        <th style="width: 40%;">Title</th>
                                        <th style="width: 30%;">Album</th>
                                        <th style="width: 10%;">Date added</th>
                                        <th style="width: 10%;">Duration</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%-- Loop through tracks in the album --%>
                                    <c:forEach var="a" items="${displayList}" varStatus="loop">
                                        <tr 
                                            data-name="${fn:escapeXml(a.name)}"
                                            data-img="${fn:escapeXml(a.img)}"
                                            data-artist="${fn:escapeXml(a.album.artist.name)}"
                                            data-id="${a.trackId}"
                                            data-file-path="${a.filePath}"
                                            onclick="handleClick(this)"
                                            style="cursor: pointer;">

                                            <%-- Row number --%>
                                            <td>${loop.index + 1}</td>

                                            <%-- Track title --%>
                                            <td class="fw-semibold">${a.name}</td>

                                            <%-- Album ID (can be replaced with album name if preferred) --%>
                                            <td>${a.album.albumId}</td>

                                            <%-- Upload date --%>
                                            <td>${a.uploadDate}</td>

                                            <%-- Duration (e.g. 3:45) --%>
                                            <td>${a.duration}</td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>

                            <%-- Hidden form to submit track data to rightContent (AJAX-like fallback) --%>
                            <form id="rightContentForm" method="post" action="right" style="display: none;">
                                <input type="hidden" name="name" id="trackName" />
                                <input type="hidden" name="img" id="trackImg" />
                                <input type="hidden" name="artist" id="trackArtist" />
                                <input type="hidden" name="redirectUrl" id="redirectUrl" />
                            </form>
                        </c:otherwise>
                    </c:choose>
                </div>


                <!-- Album description animation -->
                <script>
                    // Store session variables for later use
                    const loggedUserId = '<c:out value="${sessionScope.userId}" default=""/>';
                    const userType = '<c:out value="${sessionScope.userType}" default="guest"/>';
                    const role = '<c:out value="${sessionScope.role}" default="guest"/>';

// Make session variables globally accessible
                    window.loggedUserId = loggedUserId;
                    window.userType = userType;

// Prepare track data array for the music player
                    const allTracksData = [];

                    <%
// Populate JavaScript array from Java server-side data (Tracks)
                        List<model.Tracks> tracksForJs = (List<model.Tracks>) request.getAttribute("displayList");
                        if (tracksForJs != null && !tracksForJs.isEmpty()) {
                            for (model.Tracks tr : tracksForJs) {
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
                        }
                    %>

// Share track data with footer.js
                    window.allTracks = allTracksData;

// When DOM is ready
                    document.addEventListener('DOMContentLoaded', () => {
                        // Add click handlers for track elements
                        document.querySelectorAll('.track-item').forEach(item =>
                            item.addEventListener('click', () => handleClick(item))
                        );

                        // Add click handlers for trending elements
                        document.querySelectorAll('.trending-item').forEach(item =>
                            item.addEventListener('click', () => handleClick(item))
                        );

                        // Attach comment and button handlers
                        attachCommentFormHandler();
                        bindEditButtons();
                        bindDeleteButtons();
                        bindCancelEditButton();
                    });

// Handle click event on a track
                    function handleClick(el) {
                        const trackId = el.dataset.id;
                        const name = el.dataset.name;
                        const artist = el.dataset.artist;
                        const img = el.dataset.img;
                        const file = el.dataset.filePath;

                        // Play the selected track
                        playTrackAndDisplay(Number(trackId), name, artist, file, img);
                    }

// Exposed function to play track and update UI
                    window.playTrackAndDisplay = function (trackId, trackName, artistName, trackSource, albumImg) {
                        const foundIndex = allTracks.findIndex(t => t.trackId === trackId);

                        if (foundIndex !== -1) {
                            // Track is part of playlist
                            currentPlaylist = isShuffling ? [...shuffledTracks] : [...allTracks];
                            currentTrackIndex = isShuffling
                                    ? currentPlaylist.findIndex(t => t.trackId === trackId)
                                    : foundIndex;
                            playTrack(currentTrackIndex);
                        } else {
                            // Play single track that isn't in allTracks
                            songTitleDisplay.textContent = trackName;
                            artistNameDisplay.textContent = artistName;
                            playerCoverImage.src = albumImg;
                            audioPlayer.src = trackSource;
                            audioPlayer.play();
                            playPauseIcon.src = CONTEXT_PATH + '/img/pause.png';
                            currentTrackIndex = -1;
                            currentPlaylist = [];
                        }
                    };

// Send track info to right-content panel via fetch
                    function submitRightContent(name, img, artist, trackId) {
                        fetch('right', {
                            method: 'POST',
                            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                            body: new URLSearchParams({name, img, artist, trackId})
                        })
                                .then(r => r.text())
                                .then(html => {
                                    document.querySelector('.right-content').innerHTML = html;
                                    attachCommentFormHandler();
                                    bindEditButtons();
                                    bindDeleteButtons();
                                    bindCancelEditButton();
                                })
                                .catch(console.error);
                    }

// Comment form submit handler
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
                                        } else {
                                            alert('Lỗi: ' + data.message);
                                        }
                                    })
                                    .catch(() => alert('Lỗi gửi bình luận.'));
                        }
                    }

// Re-render comment list from server response
                    function renderComments(comments) {
                        const container = document.getElementById('commentsContainer');
                        container.innerHTML = '';
                        if (!comments || comments.length === 0) {
                            container.innerHTML = '<p class="text-muted" id="noCommentsMessage">Chưa có bình luận nào.</p>';
                            return;
                        }
                        comments.forEach(cm => container.append(createCommentElement(cm)));
                    }

// Create HTML for a single comment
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

                        // Add Edit and Delete buttons conditionally
                        const isUserComment = comment.user && userType === 'user' && String(loggedUserId) === String(comment.user.userId);
                        const isArtistComment = comment.artist && userType === 'artist' && String(loggedUserId) === String(comment.artist.artistId);
                        const isAdmin = role === 'admin';

                        if (isUserComment || isArtistComment) {
                            const editBtn = document.createElement('button');
                            editBtn.type = 'button';
                            editBtn.className = 'btn btn-primary btn-sm ms-2 edit-comment-btn';
                            editBtn.textContent = 'Sửa';
                            editBtn.dataset.commentId = comment.commentId;
                            editBtn.dataset.commentContent = comment.content;
                            header.append(editBtn);
                        }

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

// Bind Edit button to pre-fill the form for editing
                    function bindEditButtons() {
                        document.querySelectorAll('.edit-comment-btn').forEach(btn => {
                            btn.onclick = () => startEditComment(btn.dataset.commentId, btn.dataset.commentContent);
                        });
                    }

// Bind Delete button to delete comment via fetch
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
                                    body: new URLSearchParams({action: 'delete', commentId, trackId})
                                })
                                        .then(r => r.json())
                                        .then(data => {
                                            if (data.status === 'success') {
                                                renderComments(data.comments);
                                            } else {
                                                alert('Lỗi khi xóa: ' + data.message);
                                            }
                                        })
                                        .catch(() => alert('Lỗi xóa bình luận.'));
                            };
                        });
                    }

// Cancel editing comment and reset form
                    function bindCancelEditButton() {
                        const cancelBtn = document.getElementById('cancelEditBtn');
                        if (cancelBtn) {
                            cancelBtn.onclick = resetCommentForm;
                        }
                    }

// Start editing a comment
                    function startEditComment(id, content) {
                        document.getElementById('commentContent').value = content;
                        document.getElementById('commentAction').value = 'edit';
                        document.getElementById('commentIdForEdit').value = id;
                        document.getElementById('submitCommentBtn').innerText = 'Cập nhật';
                        document.getElementById('cancelEditBtn').style.display = 'inline-block';
                    }

// Reset comment form to initial state
                    function resetCommentForm() {
                        document.getElementById('commentContent').value = '';
                        document.getElementById('commentAction').value = 'add';
                        document.getElementById('commentIdForEdit').value = '';
                        document.getElementById('submitCommentBtn').innerText = 'Gửi';
                        document.getElementById('cancelEditBtn').style.display = 'none';
                    }

// Handle rating submit event
                    document.addEventListener('DOMContentLoaded', () => {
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
                                        // Reload right content after rating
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
                        };
                    });


                </script>

            </div>
            <%@include file="/WEB-INF/include/rightcontent.jsp"%>
        </div>
        <!-- Include the footer with player -->

        <%@include file="/WEB-INF/include/footer.jsp"%>
    </body>
</html>
