package util;

import com.mpatric.mp3agic.Mp3File;
import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.net.URL;
import java.util.UUID;

/**
 * Utility class for audio processing, especially for retrieving MP3 duration.
 * This class downloads an audio file temporarily and reads its metadata using
 * the mp3agic library.
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class AudioUtil {

    /**
     * Retrieves the duration of an MP3 file from a given URL. The duration is
     * returned in "mm:ss" format.
     *
     * @param fileUrl the direct URL to the MP3 file
     * @return the duration string (e.g., "03:45"), or "00:00" if failed
     */
    public static String getDuration(String fileUrl) {
        // Check if URL is null or empty
        if (fileUrl == null || fileUrl.trim().isEmpty()) {
            System.err.println("File URL is null or empty.");
            return "00:00";
        }

        File tempFile = null;

        try {
            // Generate a temporary filename with .mp3 extension
            String tempFileName = "temp_" + UUID.randomUUID() + ".mp3";

            // Create the temp file in system temp directory
            tempFile = new File(System.getProperty("java.io.tmpdir"), tempFileName);

            // Download file from URL and save to tempFile
            try (
                     BufferedInputStream in = new BufferedInputStream(new URL(fileUrl).openStream());  FileOutputStream out = new FileOutputStream(tempFile)) {
                byte[] buffer = new byte[4096];
                int count;
                while ((count = in.read(buffer)) != -1) {
                    out.write(buffer, 0, count);
                }
            }

            // Read duration using mp3agic
            Mp3File mp3File = new Mp3File(tempFile);
            long durationInSeconds = mp3File.getLengthInSeconds();
            long minutes = durationInSeconds / 60;
            long seconds = durationInSeconds % 60;

            return String.format("%02d:%02d", minutes, seconds);

        } catch (Exception e) {
            // Handle any error gracefully
            System.err.println("Error getting duration for URL: " + fileUrl);
            e.printStackTrace();
            return "00:00";
        } finally {
            // Clean up temp file if it exists
            if (tempFile != null && tempFile.exists()) {
                tempFile.delete();
            }
        }
    }
}
