<%-- 
    Document   : AlbumList
    Created on : Jul 3, 2025, 9:52:22 AM
    Author     : Group 4 - SE1902
--%>
<footer>
    <div class="music-player">
        <!-- Song Information Section -->
        <div class="song-info">
            <!-- Album cover image -->
            <img id="player-cover-image" src="<%=request.getContextPath()%>/img/thanhnhac.png" alt="cover" class="cover" />

            <!-- Song title and artist name -->
            <div class="info-song">
                <h4 id="song-title">No Song</h4>
                <p id="artist-name">...</p>
            </div>

            <!-- Add to Playlist button -->
            <button class="btn btn-sm" id="addToPlaylistBtn" title="Add To Playlist">
                <i class="bi bi-plus-circle"></i>
            </button>
        </div>

        <!-- Playback Control Buttons -->
        <div class="control">
            <div class="control-buttons">
                <!-- Shuffle -->
                <button class="control-btn">
                    <img src="<%=request.getContextPath()%>/img/shuffle.png" alt="Shuffle">
                </button>
                <!-- Previous Track -->
                <button id="prevBtn" class="control-btn">
                    <img src="<%=request.getContextPath()%>/img/previous.png" alt="Previous">
                </button>
                <!-- Play/Pause Button -->
                <button id="playPauseBtn" class="play-btn">
                    <img id="playPauseIcon" src="<%=request.getContextPath()%>/img/play.png" alt="Play">
                </button>
                <!-- Next Track -->
                <button id="nextBtn" class="control-btn">
                    <img src="<%=request.getContextPath()%>/img/next.png" alt="Next">
                </button>
                <!-- Repeat -->
                <button class="control-btn">
                    <img src="<%=request.getContextPath()%>/img/repeat.png" alt="Repeat">
                </button>
            </div>

            <!-- Playback Timeline -->
            <div class="time">
                <span id="currentTime">0:00</span>
                <input type="range" id="progress" value="0">
                <span id="duration">0:00</span>
            </div>
        </div>

        <!-- Volume Control Section -->
        <div class="volume">
            <button class="volume-btn">
                <img src="<%=request.getContextPath()%>/img/volume.png" alt="Volume">
            </button>
            <input type="range" id="progress-volume" value="0">
        </div>
    </div>

    <!-- Hidden HTML5 audio element used for playback -->
    <audio id="audio" src=""></audio>
</footer>

<!-- Bootstrap JavaScript bundle -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

<!-- Auto-open modal if viewing albumTracks page -->
<c:if test="${param.view == 'albumTracks'}">
    <script>
        document.addEventListener('DOMContentLoaded', function () {
            // Open the tracks modal on page load
            var modalEl = document.getElementById('tracksModal');
            var modal = new bootstrap.Modal(modalEl);
            modal.show();

            // Handle play button click inside the modal
            var audioPlayer = document.getElementById('audioPlayer');
            if (audioPlayer) {
                document.querySelectorAll('#tracksModal .play-btn').forEach(function (btn) {
                    btn.addEventListener('click', function () {
                        var url = btn.getAttribute('data-file-path');
                        if (!url) {
                            console.warn('Missing data-file-path on button');
                            return;
                        }
                        // Load and play the selected track
                        audioPlayer.src = url;
                        audioPlayer.currentTime = 0;
                        audioPlayer.play().catch(function (err) {
                            console.error('Playback error:', err);
                        });
                    });
                });
            }
        });
    </script>
</c:if>

<!-- Define context path constant for JavaScript use -->
<script>
    const CONTEXT_PATH = '<%= request.getContextPath()%>';
</script>

<!-- Store session user ID for JS access -->
<script>
    window.sessionUserId = ${sessionScope.userId};
</script>

<!-- Load header and footer JavaScript logic -->
<script src="<%=request.getContextPath()%>/asset/js/header.js"></script>
<script src="<%=request.getContextPath()%>/asset/js/footer.js"></script>
