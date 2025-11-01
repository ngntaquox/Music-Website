// Danh sách các câu placeholder
const placeholders = [
    "What do you want to play?",
    "Search for your favorite song",
    "Looking for something new?",
    "I heard you are a music lover ^_^",
    "You absolutely have a taste for music, bestie",
    "Another day, another play . Let's vide ♪⁠┌⁠|⁠∵⁠|⁠┘⁠♪⁠",
    "Hey, how do you always make such iconic playlists, queen?"
];

// Hàm random
function getRandomPlaceholder() {
    const index = Math.floor(Math.random() * placeholders.length);
    return placeholders[index];
}

// Gán vào input khi trang load
window.addEventListener("DOMContentLoaded", () => {
    const input = document.getElementById("searchInput");
    input.placeholder = getRandomPlaceholder();
});