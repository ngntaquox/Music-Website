// asset/js/footer.js

// Khai báo các biến toàn cục để quản lý trạng thái của player
let allTracks = window.allTracks || []; // Lấy danh sách bài hát từ main.jsp
let currentTrackIndex = -1; // Chỉ số của bài hát hiện tại trong danh sách
let currentPlaylist = []; // Danh sách bài hát hiện tại đang được sử dụng (có thể là allTracks hoặc shuffledTracks)
let shuffledTracks = []; // Danh sách bài hát đã xáo trộn
let isShuffling = false; // Trạng thái xáo trộn
let isRepeatingOne = false; // Trạng thái lặp lại 1 bài
let isRepeatingAll = false; // Trạng thái lặp lại toàn bộ playlist

// Lấy các phần tử DOM cần thiết khi DOM đã tải xong
document.addEventListener('DOMContentLoaded', function () {
    console.log("DOM đã tải xong. Bắt đầu khởi tạo footer.js");

    // Các phần tử của footer player
    const audioPlayer = document.getElementById('audio');
    const songTitleDisplay = document.getElementById('song-title');
    const artistNameDisplay = document.getElementById('artist-name');
    const playerCoverImage = document.getElementById('player-cover-image');
    const playPauseBtn = document.getElementById('playPauseBtn');
    const playPauseIcon = document.getElementById('playPauseIcon');
    const progress = document.getElementById('progress');
    const currentTimeSpan = document.getElementById('currentTime');
    const durationSpan = document.getElementById('duration');
    const volumeRange = document.getElementById('progress-volume');

    // Các nút điều khiển mới
    const prevBtn = document.getElementById('prevBtn');
    const nextBtn = document.getElementById('nextBtn');
    // Lấy nút cha bằng querySelector và sau đó lấy phần tử
    const shuffleBtnElement = document.querySelector('.control-btn img[alt="Shuffle"]');
    const shuffleBtn = shuffleBtnElement ? shuffleBtnElement.parentElement : null;

    const repeatBtnElement = document.querySelector('.control-btn img[alt="Repeat"]');
    const repeatBtn = repeatBtnElement ? repeatBtnElement.parentElement : null;

    // Kiểm tra xem các phần tử DOM đã được tìm thấy chưa
    console.log("Các phần tử DOM:");
    console.log("audioPlayer:", audioPlayer);
    console.log("songTitleDisplay:", songTitleDisplay);
    console.log("artistNameDisplay:", artistNameDisplay);
    console.log("playerCoverImage:", playerCoverImage);
    console.log("playPauseBtn:", playPauseBtn);
    console.log("playPauseIcon:", playPauseIcon);
    console.log("progress:", progress);
    console.log("currentTimeSpan:", currentTimeSpan);
    console.log("durationSpan:", durationSpan);
    console.log("volumeRange:", volumeRange);
    console.log("prevBtn:", prevBtn);
    console.log("nextBtn:", nextBtn);
    console.log("shuffleBtn:", shuffleBtn);
    console.log("repeatBtn:", repeatBtn);


    // Hàm tiện ích để format thời gian
    function formatTime(seconds) {
        const minutes = Math.floor(seconds / 60);
        const secs = Math.floor(seconds % 60);
        return `${minutes}:${secs < 10 ? '0' : ''}${secs}`;
    }

    // Hàm để tải và phát một bài hát từ index trong currentPlaylist
    function playTrack(index) {
        console.log(`hahah playTrack(${index})...🟡 ĐANG CHẠY HÀM playTrack THẬT`);

        if (index < 0 || index >= currentPlaylist.length) {
            console.warn("Chỉ số bài hát không hợp lệ:", index, "trong currentPlaylist có", currentPlaylist.length, "bài.");
            return;
        }

        currentTrackIndex = index;
        const track = currentPlaylist[currentTrackIndex];
        console.log("Đang phát bài:", track);

        // 1. Cập nhật thông tin trên footer player
        songTitleDisplay.textContent = track.name;
        artistNameDisplay.textContent = track.artist;
        playerCoverImage.src = track.img;

        // 2. Cập nhật nguồn nhạc và phát
        audioPlayer.src = track.source;
        audioPlayer.play();
        playPauseIcon.src = CONTEXT_PATH + '/img/pause.png'; // Đổi icon thành Pause

        // 3. Gửi yêu cầu đến PlayServlet để lưu lịch sử
        console.log(`Gửi yêu cầu lưu lịch sử cho track ID: ${track.trackId}`);
        fetch(`${CONTEXT_PATH}/play?id=${track.trackId}`, {method: 'GET'})
                .then(response => {
                    if (!response.ok) {
                        console.warn('Không thể lưu lịch sử. Lỗi server: ' + response.status);
                    } else {
                        console.log('Đã gửi yêu cầu lưu lịch sử thành công cho track ID: ' + track.trackId);
                    }
                })
                .catch(error => {
                    console.error('Lỗi khi gửi yêu cầu lưu lịch sử:', error);
                });
        submitRightContent(track.name, track.img, track.artist, track.trackId);

        const addToPlaylistBtn = document.getElementById('addToPlaylistBtn');
        if (addToPlaylistBtn && track.trackId) {
            addToPlaylistBtn.onclick = () => {
                window.location.href = `${CONTEXT_PATH}/playlist?view=addTrack&trackId=${track.trackId}`;
            };
        }

    }

    // Hàm public để các phần khác của trang gọi khi click bài hát
    window.playTrackAndDisplay = function (trackId, trackName, artistName, trackSource, albumImg) {
        console.log(`playTrackAndDisplay được gọi cho Track ID: ${trackId}`);
        // Tìm vị trí của bài hát trong danh sách allTracks
        const foundIndex = allTracks.findIndex(t => t.trackId === trackId);
        console.log("allTracks:", allTracks);
        console.log("foundIndex trong allTracks:", foundIndex);

        if (foundIndex !== -1) {
            // Nếu tìm thấy, cập nhật currentTrackIndex và playlist hiện tại
            currentPlaylist = isShuffling ? [...shuffledTracks] : [...allTracks];
            console.log("currentPlaylist sau khi cập nhật (có/không shuffle):", currentPlaylist);

            // Nếu đang shuffle, cần tìm vị trí của bài hát này trong shuffledTracks
            if (isShuffling) {
                currentTrackIndex = currentPlaylist.findIndex(t => t.trackId === trackId);
                console.log("Đang shuffle. currentTrackIndex trong shuffledTracks:", currentTrackIndex);
            } else {
                currentTrackIndex = foundIndex;
                console.log("Không shuffle. currentTrackIndex trong allTracks:", currentTrackIndex);
            }
            playTrack(currentTrackIndex); // Phát bài hát
        } else {
            console.warn("Bài hát được phát không có trong allTracks. Không thể thiết lập playlist cho Next/Prev.");
            // Nếu bài hát không có trong allTracks (ví dụ: phát một bài duy nhất từ đâu đó)
            // Cập nhật thông tin và phát, nhưng không thiết lập currentTrackIndex cho next/prev
            songTitleDisplay.textContent = trackName;
            artistNameDisplay.textContent = artistName;
            playerCoverImage.src = albumImg;
            audioPlayer.src = trackSource;
            audioPlayer.play();
            playPauseIcon.src = CONTEXT_PATH + '/img/pause.png';
            currentTrackIndex = -1; // Đặt về -1 để báo hiệu không thuộc playlist
            currentPlaylist = []; // Xóa playlist hiện tại
        }
    };


    // --- Lắng nghe sự kiện của Audio Player ---
    audioPlayer.addEventListener('loadedmetadata', () => {
        console.log("Audio metadata loaded. Duration:", audioPlayer.duration);
        durationSpan.textContent = formatTime(audioPlayer.duration);
        progress.max = audioPlayer.duration;
    });

    audioPlayer.addEventListener('timeupdate', () => {
        // console.log("Time update:", audioPlayer.currentTime); // Có thể quá nhiều log
        currentTimeSpan.textContent = formatTime(audioPlayer.currentTime);
        // Chỉ cập nhật progress nếu người dùng không đang kéo
        if (!progress.dataset.dragging) {
            progress.value = audioPlayer.currentTime;
        }
    });

    audioPlayer.addEventListener('ended', () => {
        console.log("Bài hát kết thúc.");
        if (isRepeatingOne) {
            console.log("Chế độ lặp lại một bài. Phát lại.");
            audioPlayer.play(); // Lặp lại bài hiện tại
        } else if (isRepeatingAll) {
            console.log("Chế độ lặp lại toàn bộ playlist. Chuyển bài tiếp theo.");
            nextTrack(); // Chuyển sang bài tiếp theo trong playlist và lặp lại nếu hết
        } else {
            // Nếu không lặp, kiểm tra xem có bài tiếp theo không
            if (currentTrackIndex !== -1 && currentTrackIndex < currentPlaylist.length - 1) {
                console.log("Không lặp, còn bài tiếp theo. Chuyển bài.");
                nextTrack(); // Chuyển sang bài tiếp theo
            } else {
                console.log("Hết playlist, dừng lại.");
                // Hết playlist, dừng lại
                playPauseIcon.src = CONTEXT_PATH + '/img/play.png';
                audioPlayer.pause();
                audioPlayer.currentTime = 0;
            }
        }
    });

    // --- Điều khiển người dùng tương tác với thanh progress và volume ---
    progress.addEventListener('input', () => {
        console.log("Progress bar input. Setting current time to:", progress.value);
        audioPlayer.currentTime = progress.value;
    });
    // Giữ trạng thái kéo của thanh progress để tránh bị giật khi timeupdate
    progress.addEventListener('mousedown', () => {
        console.log("Progress bar mousedown (dragging).");
        progress.dataset.dragging = 'true';
    });
    progress.addEventListener('mouseup', () => {
        console.log("Progress bar mouseup (stop dragging).");
        delete progress.dataset.dragging;
    });


    if (volumeRange) {
        volumeRange.addEventListener('input', () => {
            console.log("Volume range input. Setting volume to:", volumeRange.value / 100);
            audioPlayer.volume = volumeRange.value / 100;
        });
        audioPlayer.volume = 0.5; // Âm lượng mặc định
        volumeRange.value = 50;
        console.log("Âm lượng ban đầu:", audioPlayer.volume);
    }

    if (playPauseBtn) {
        playPauseBtn.addEventListener('click', () => {
            console.log("Nút Play/Pause được click.");
            if (!audioPlayer.src) { // Nếu chưa có bài hát nào được tải
                if (currentPlaylist.length > 0) {
                    console.log("Chưa có bài hát. Phát bài đầu tiên trong playlist.");
                    playTrack(0); // Phát bài đầu tiên trong playlist nếu có
                } else {
                    console.warn("Không có bài hát nào trong playlist để phát.");
                }
                return;
            }

            if (audioPlayer.paused) {
                console.log("Đang tạm dừng. Tiếp tục phát.");
                audioPlayer.play();
                playPauseIcon.src = CONTEXT_PATH + '/img/pause.png';
            } else {
                console.log("Đang phát. Tạm dừng.");
                audioPlayer.pause();
                playPauseIcon.src = CONTEXT_PATH + '/img/play.png';
            }
        });
    }

    // --- Logic cho các nút Next/Previous/Shuffle/Repeat ---

    // Nút Previous
    if (prevBtn) {
        prevBtn.addEventListener('click', () => {
            console.log("Nút Previous được click.");
            if (currentPlaylist.length === 0 || currentTrackIndex === -1) {
                console.warn("Không có playlist hoặc bài hát đang phát. Không thể chuyển bài trước.");
                return;
            }

            if (audioPlayer.currentTime > 3) { // Nếu đã phát được hơn 3 giây, tua lại từ đầu bài hiện tại
                console.log("Thời gian hiện tại > 3s. Tua lại bài hiện tại.");
                audioPlayer.currentTime = 0;
            } else {
                let newIndex = currentTrackIndex - 1;
                if (newIndex < 0) {
                    newIndex = currentPlaylist.length - 1; // Quay lại bài cuối cùng
                    console.log("Đã về đầu playlist. Chuyển đến cuối playlist.");
                }
                console.log("Chuyển từ index", currentTrackIndex, "sang index", newIndex);
                playTrack(newIndex);
            }
        });
    }

    // Nút Next
    if (nextBtn) {
        nextBtn.addEventListener('click', () => {
            console.log("Nút Next được click.");
            if (currentPlaylist.length === 0 || currentTrackIndex === -1) {
                console.warn("Không có playlist hoặc bài hát đang phát. Không thể chuyển bài tiếp theo.");
                return;
            }
            nextTrack();
        });
    }

    function nextTrack() {
        console.log("Hàm nextTrack() được gọi.");
        if (currentPlaylist.length === 0) {
            console.warn("currentPlaylist trống rỗng. Không thể chuyển bài.");
            return;
        }

        let newIndex = currentTrackIndex + 1;
        if (newIndex >= currentPlaylist.length) {
            newIndex = 0; // Quay lại bài đầu tiên khi hết playlist
            console.log("Đã đến cuối playlist. Quay lại bài đầu tiên.");
        }
        console.log("Chuyển từ index", currentTrackIndex, "sang index", newIndex);
        playTrack(newIndex);
    }

    // Nút Shuffle
    if (shuffleBtn) {
        shuffleBtn.style.opacity = '0.5';
        shuffleBtn.addEventListener('click', () => {
            console.log("Nút Shuffle được click. Trạng thái cũ:", isShuffling);
            isShuffling = !isShuffling;
            if (isShuffling) {
                console.log("Chế độ Shuffle BẬT.");
                // Tạo danh sách xáo trộn và tìm vị trí của bài hát hiện tại trong danh sách mới
                shuffledTracks = [...allTracks];
                for (let i = shuffledTracks.length - 1; i > 0; i--) {
                    const j = Math.floor(Math.random() * (i + 1));
                    [shuffledTracks[i], shuffledTracks[j]] = [shuffledTracks[j], shuffledTracks[i]];
                }
                currentPlaylist = shuffledTracks;

                // Cố gắng giữ bài hát hiện tại nếu nó đã được phát
                if (currentTrackIndex !== -1 && allTracks.length > 0) {
                    const currentTrack = allTracks[currentTrackIndex]; // Lấy bài hát từ danh sách gốc
                    // Tìm vị trí của bài hát này trong playlist mới đã xáo trộn
                    currentTrackIndex = currentPlaylist.findIndex(t => t.trackId === currentTrack.trackId);
                    if (currentTrackIndex === -1) { // Nếu không tìm thấy (lỗi logic), reset về 0
                        currentTrackIndex = 0;
                    }
                    console.log("Đã giữ bài hát hiện tại trong playlist xáo trộn. New index:", currentTrackIndex);
                } else {
                    currentTrackIndex = 0; // Nếu chưa có bài nào được chọn, bắt đầu từ đầu playlist xáo trộn
                    console.log("Chưa có bài nào đang phát. Bắt đầu từ bài đầu tiên của playlist xáo trộn.");
                }

                shuffleBtn.style.opacity = '1'; // Màu xanh lá khi bật
            } else {
                console.log("Chế độ Shuffle TẮT.");
                // Chuyển về danh sách gốc và tìm lại vị trí của bài hát hiện tại
                const currentTrackId = currentPlaylist[currentTrackIndex] ? currentPlaylist[currentTrackIndex].trackId : null;
                currentPlaylist = allTracks; // Quay lại playlist gốc

                if (currentTrackId !== null) {
                    currentTrackIndex = currentPlaylist.findIndex(t => t.trackId === currentTrackId);
                    if (currentTrackIndex === -1) { // Nếu không tìm thấy, reset về 0
                        currentTrackIndex = 0;
                    }
                    console.log("Đã trở về playlist gốc. Bài hát hiện tại ở index:", currentTrackIndex);
                } else {
                    currentTrackIndex = 0; // Nếu không có bài nào đang phát, về đầu danh sách gốc
                    console.log("Không có bài nào đang phát. Đặt index về 0 trong playlist gốc.");
                }
                shuffleBtn.style.opacity = '0.5'; // Màu trắng khi tắt

            }
            console.log("Current playlist sau shuffle/unshuffle:", currentPlaylist);
        });
    }

    // Nút Repeat
    if (repeatBtn) {
        // Đặt trạng thái ban đầu của nút repeat (màu trắng và không lặp)
        repeatBtn.style.opacity = '0.5'; // Màu trắng mặc định
        audioPlayer.loop = false; // Đảm bảo không lặp khi khởi tạo

        repeatBtn.addEventListener('click', () => {
            console.log("Nút Repeat được click.");
            isRepeatingOne = !isRepeatingOne; // Đảo ngược trạng thái lặp lại một bài

            if (isRepeatingOne) {
                console.log("Chế độ lặp lại MỘT BÀI BẬT.");
                audioPlayer.loop = true; // Bật loop của thẻ audio
                repeatBtn.style.opacity = '1'; // Đổi màu thành xanh lá cây
                // Không cần tắt shuffle hay thay đổi currentPlaylist ở đây
                // isShuffling = false; // Bỏ dòng này
                // if (shuffleBtn) shuffleBtn.style.color = '#fff'; // Bỏ dòng này
                // currentPlaylist = [...allTracks]; // Bỏ dòng này
            } else {
                console.log("Chế độ lặp lại MỘT BÀI TẮT.");
                audioPlayer.loop = false; // Tắt loop của thẻ audio
                repeatBtn.style.opacity = '0.5'; // Đổi màu về trắng
            }
            // Đảm bảo isRepeatingAll luôn là false vì chỉ có 1 chế độ lặp
            isRepeatingAll = false;
        });
    }

    // --- Khởi tạo trạng thái ban đầu của player khi DOM tải xong ---
    songTitleDisplay.textContent = "No Song";
    artistNameDisplay.textContent = "...";
    playerCoverImage.src = CONTEXT_PATH + '/img/thanhnhac.png'; // Ảnh mặc định cho footer player
    audioPlayer.src = ""; // Xóa src mặc định của audio player
    audioPlayer.pause();
    playPauseIcon.src = CONTEXT_PATH + '/img/play.png';
    currentTimeSpan.textContent = "0:00";
    durationSpan.textContent = "0:00";
    progress.value = 0;

    // Gán playlist ban đầu
    currentPlaylist = [...allTracks];
    console.log("Playlist ban đầu (currentPlaylist):", currentPlaylist);
    console.log("Tổng số bài hát trong allTracks:", allTracks.length);

    // Đặt màu mặc định cho các nút
    if (shuffleBtn)
        shuffleBtn.style.color = '#fff';
    if (repeatBtn)
        repeatBtn.style.color = '#fff';
});