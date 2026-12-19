package utils;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Paths;
import java.util.Map;
import java.util.Properties;
import java.util.Set;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;

public class FileUtil {

	private static final Set<String> ALLOWED_EXTENSIONS = Set.of(
			".jpg", ".jpeg", ".png", ".gif", ".webp");

	private static Cloudinary cloudinaryInstance;

	private static synchronized Cloudinary getCloudinary() {
		if (cloudinaryInstance != null) {
			return cloudinaryInstance;
		}

		// Ưu tiên đọc từ biến môi trường (khi deploy lên Render/Railway/Docker)
		String cloudName = System.getenv("CLOUDINARY_CLOUD_NAME");
		String apiKey = System.getenv("CLOUDINARY_API_KEY");
		String apiSecret = System.getenv("CLOUDINARY_API_SECRET");

		// Nếu chạy local thì đọc từ src/main/java/cloudinary.properties
		if (isBlank(cloudName) || isBlank(apiKey) || isBlank(apiSecret)) {
			Properties props = new Properties();
			try (InputStream is = FileUtil.class.getClassLoader().getResourceAsStream("cloudinary.properties")) {
				if (is != null) {
					props.load(is);
					cloudName = props.getProperty("cloudinary.cloud_name");
					apiKey = props.getProperty("cloudinary.api_key");
					apiSecret = props.getProperty("cloudinary.api_secret");
				}
			} catch (IOException e) {
				throw new RuntimeException("Không thể đọc file cloudinary.properties!", e);
			}
		}

		if (isBlank(cloudName) || isBlank(apiKey) || isBlank(apiSecret)) {
			throw new IllegalStateException("Chưa cấu hình Cloudinary (CLOUDINARY_CLOUD_NAME / API_KEY / API_SECRET)!");
		}

		cloudinaryInstance = new Cloudinary(ObjectUtils.asMap(
				"cloud_name", cloudName.trim(),
				"api_key", apiKey.trim(),
				"api_secret", apiSecret.trim(),
				"secure", true));
		return cloudinaryInstance;
	}

	public static String upload(HttpServletRequest req, String fieldName, String folder)
			throws IOException, ServletException {
		Part part = req.getPart(fieldName);

		if (part == null || part.getSize() == 0) {
			return null;
		}

		String submittedFileName = part.getSubmittedFileName();
		if (submittedFileName == null || submittedFileName.trim().isEmpty()) {
			return null;
		}

		String originalName = Paths.get(submittedFileName).getFileName().toString();
		String extension = getExtension(originalName).toLowerCase();

		if (!ALLOWED_EXTENSIONS.contains(extension)) {
			throw new IllegalArgumentException("Chỉ chấp nhận file ảnh (.jpg, .jpeg, .png, .gif, .webp)!");
		}

		byte[] fileBytes;
		try (InputStream is = part.getInputStream()) {
			fileBytes = is.readAllBytes();
		}

		// Chuẩn hóa tên folder trên Cloudinary (ví dụ "/uploads/products" ->
		// "polycoffee/products")
		String cloudFolder = "polycoffee/products";
		Map<?, ?> uploadResult = getCloudinary().uploader().upload(fileBytes, ObjectUtils.asMap(
				"folder", cloudFolder,
				"resource_type", "image"));

		return (String) uploadResult.get("secure_url");
	}

	public static boolean delete(HttpServletRequest req, String folder, String imageUrlOrFileName) {
		if (isBlank(imageUrlOrFileName)) {
			return false;
		}

		// Nếu là ảnh trên Cloudinary -> tách public_id và xóa trên Cloudinary
		if (imageUrlOrFileName.contains("res.cloudinary.com")) {
			try {
				int uploadIdx = imageUrlOrFileName.indexOf("/upload/");
				if (uploadIdx != -1) {
					String path = imageUrlOrFileName.substring(uploadIdx + "/upload/".length());
					path = path.replaceFirst("^v\\d+/", "");
					int dotIdx = path.lastIndexOf('.');
					String publicId = dotIdx > 0 ? path.substring(0, dotIdx) : path;
					getCloudinary().uploader().destroy(publicId, ObjectUtils.emptyMap());
					return true;
				}
			} catch (Exception e) {
				e.printStackTrace();
			}
			return false;
		}

		// Fallback: xóa file local cũ (nếu còn)
		String realPath = req.getServletContext().getRealPath(folder);
		if (realPath == null) {
			return false;
		}
		File file = new File(realPath, imageUrlOrFileName);
		if (file.exists() && file.isFile()) {
			return file.delete();
		}
		return false;
	}

	private static String getExtension(String fileName) {
		int dotIndex = fileName.lastIndexOf('.');
		if (dotIndex < 0) {
			return "";
		}
		return fileName.substring(dotIndex);
	}

	private static boolean isBlank(String s) {
		return s == null || s.trim().isEmpty();
	}
}