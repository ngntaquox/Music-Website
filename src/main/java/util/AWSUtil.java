package util;

import com.amazonaws.auth.AWSStaticCredentialsProvider;
import com.amazonaws.auth.BasicAWSCredentials;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;
import com.amazonaws.services.s3.model.ObjectListing;
import com.amazonaws.services.s3.model.S3ObjectSummary;

import java.net.URI;
import java.net.URISyntaxException;
import java.util.List;

/**
 * Utility class for handling Amazon S3 operations, including: - Initializing S3
 * client - Extracting object key from URL - Deleting a folder (prefix) and all
 * its contents
 *
 * @author Group 4 - SE1902 10/06/2025
 */
public class AWSUtil {

    // Amazon S3 client (singleton instance)
    private static AmazonS3 s3Client;

    // AWS credentials and region configuration (replace with environment variables in production)
    private static final String ACCESS_KEY = System.getenv("AWS_ACCESS_KEY_ID");
    private static final String SECRET_KEY = System.getenv("AWS_SECRET_ACCESS_KEY");
    private static final String REGION = "ap-southeast-2"; // Your AWS region
    public static final String BUCKET = "my-musicapp-storage"; // Your S3 bucket name

    /**
     * Lazily initializes and returns the Amazon S3 client.
     *
     * @return an initialized AmazonS3 instance
     */
    public static AmazonS3 getS3Client() {
        if (s3Client == null) {
            BasicAWSCredentials creds = new BasicAWSCredentials(ACCESS_KEY, SECRET_KEY);
            s3Client = AmazonS3ClientBuilder.standard()
                    .withRegion(REGION)
                    .withCredentials(new AWSStaticCredentialsProvider(creds))
                    .build();
        }
        return s3Client;
    }

    /**
     * Extracts the object key from a given S3 URL. For example, given
     * "https://bucket.s3.amazonaws.com/folder/file.mp3" it returns
     * "folder/file.mp3"
     *
     * @param url full S3 object URL
     * @return extracted object key (relative path in bucket)
     */
    public static String extractKeyFromUrl(String url) {
        try {
            URI uri = new URI(url);
            String path = uri.getPath(); // e.g., "/folder/file.mp3"
            if (path.startsWith("/")) {
                return path.substring(1); // Remove leading "/"
            }
            return path;
        } catch (URISyntaxException e) {
            // Return original URL for debugging if parsing fails
            return url;
        }
    }

    /**
     * Deletes all objects within a "folder" (prefix) in the S3 bucket. This
     * method handles pagination of results using listNextBatchOfObjects.
     *
     * @param folderName the folder path (prefix) to delete
     */
    public static void deleteFolder(String folderName) {
        AmazonS3 s3Client = getS3Client();

        // Ensure the folder name ends with "/" to match S3 folder convention
        if (!folderName.endsWith("/")) {
            folderName += "/";
        }

        // Get all objects under the folder prefix
        ObjectListing objectListing = s3Client.listObjects(BUCKET, folderName);
        List<S3ObjectSummary> summaries = objectListing.getObjectSummaries();

        // Delete each object in the current batch
        for (S3ObjectSummary obj : summaries) {
            s3Client.deleteObject(BUCKET, obj.getKey());
        }

        // Continue deleting if there are more objects (pagination)
        while (objectListing.isTruncated()) {
            objectListing = s3Client.listNextBatchOfObjects(objectListing);
            summaries = objectListing.getObjectSummaries();
            for (S3ObjectSummary obj : summaries) {
                s3Client.deleteObject(BUCKET, obj.getKey());
            }
        }
    }
}
