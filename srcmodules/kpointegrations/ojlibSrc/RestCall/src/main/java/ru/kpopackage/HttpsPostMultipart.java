package ru.kpopackage;
import java.io.*;
import java.net.URL;
import java.net.URLConnection;
import java.net.URLDecoder;
import java.nio.charset.Charset;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.security.KeyManagementException;
import java.security.NoSuchAlgorithmException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.logging.Level;
import java.util.stream.Collectors;

import javax.net.ssl.HttpsURLConnection;
import javax.net.ssl.SNIHostName;
import javax.net.ssl.SNIServerName;
import javax.net.ssl.SSLContext;
import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocketFactory;

import ru.kpopackage.persistance.AnswerData;
import ru.kpopackage.persistance.BaseRestAnswer;

public class HttpsPostMultipart {
	
	private String boundary;
	private HttpsURLConnection conn;
	private String charset;
	private OutputStream outputStream;
	private PrintWriter writer;
	
	
	public static String sayMeow(int count) {
		
		final StringBuilder bld = new StringBuilder(count);
		for (int i = 0; i < count; i++) {
			
			bld.append("Meow ");
		}
		return  bld.toString();
	}
	
	/**
	 * This constructor initializes a new HTTP POST request with content type
	 * is set to multipart/form-data
	 *
	 * @param requestURL
	 * @param charset
	 * @param headers
	 * @return 
	 * @throws IOException
	 * @throws NoSuchAlgorithmException 
	 * @throws KeyManagementException 
	 */
	public void httpsPost(String requestURL, String charset, Map<String, String> headers) throws IOException, NoSuchAlgorithmException, KeyManagementException {
		
		this.charset = charset;
		boundary = UUID.randomUUID().toString();
		
		final URL url = new URL(requestURL);
		
		final SSLParameters sslParameters = new SSLParameters();
		final List<SNIServerName> sniHostNames = new ArrayList<>(1);
		sniHostNames.add(new SNIHostName(url.getHost()));
		sslParameters.setServerNames(sniHostNames);
		SSLContext context = null;
		context = SSLContext.getInstance(Constants.TLS_V);
		context.init(null, null, null);
		
		final SSLSocketFactory wrappedSSLSocketFactory = new SSLSocketFactoryWrapper(context.getSocketFactory(), sslParameters);
		HttpsURLConnection.setDefaultSSLSocketFactory(wrappedSSLSocketFactory);
		
		conn = (HttpsURLConnection) url.openConnection();
		conn.setRequestMethod(Constants.POST);
		conn.setUseCaches(false);
		conn.setDoOutput(true);	// indicates POST method
		conn.setDoInput(true);
		final String contentType = "multipart/form-data; charset=utf-8; boundary=%s".formatted(boundary);
		conn.setRequestProperty(Constants.CONTENT_TYPE, contentType);
		
		if (headers != null && headers.size() > 0) {
			
			final Iterator<String> it = headers.keySet().iterator();
			while (it.hasNext()) {
				final String key = it.next();
				conn.setRequestProperty(key, headers.get(key));
			}
		}
		outputStream = conn.getOutputStream();
		writer = new PrintWriter(new OutputStreamWriter(outputStream, charset), true);
	}
	
	/**
	 * Adds a form field to the request
	 *
	 * @param name  field name
	 * @param value field value
	 */
	public void addFormField(String name, String value) {
		
		writer.append("--" + boundary).append(Constants.LINE);
		writer.append("Content-Disposition: form-data; name=\"" + name + "\"").append(Constants.LINE);
		writer.append("Content-Type: text/plain; charset=" + charset).append(Constants.LINE);
		writer.append(Constants.LINE);
		writer.append(value).append(Constants.LINE);
		writer.flush();
	}
	
	/**
	 * Adds a upload file section to the request
	 *
	 * @param fieldName
	 * @param uploadFile
	 * @throws IOException
	 */
	public void addFilePart(String fieldName, File uploadFile)
			throws IOException {
		final String fileName = uploadFile.getName();
		writer.append("--" + boundary).append(Constants.LINE);
		writer.append("Content-Disposition: form-data; name=\"" + fieldName + "\"; filename=\"" + fileName + "\"").append(Constants.LINE);
		writer.append("Content-Type: " + URLConnection.guessContentTypeFromName(fileName)).append(Constants.LINE);
		writer.append("Content-Transfer-Encoding: binary").append(Constants.LINE);
		writer.append(Constants.LINE);
		writer.flush();
		
		try (FileInputStream inputStream = new FileInputStream(uploadFile)) {
			
			final byte[] buffer = new byte[4096];
			int bytesRead = -1;
			while ((bytesRead = inputStream.read(buffer)) != -1) {
				outputStream.write(buffer, 0, bytesRead);
			}
			outputStream.flush();
			writer.append(Constants.LINE);
			writer.flush();
		}
	}
	
	/**
	 * Completes the request and receives response from the server.
	 *
	 * @return String as response in case the server returned
	 * status OK, otherwise an exception is thrown.
	 * @throws IOException
	 */
	public AnswerData finish() throws IOException {
		
		writer.flush();
		writer.append("--" + boundary + "--").append(Constants.LINE);
		writer.close();
		InputStream is = null;
		final Map<String, Object> rawHeaders = new HashMap<>();
		final int status = conn.getResponseCode();
		final Map<String, List<String>> headerMap = conn.getHeaderFields();
		headerMap.keySet().forEach(key -> rawHeaders.put(key, headerMap.get(key).get(0)));
		final AnswerData answerData = AnswerData
			.builder()
			.code(status)
			.codeDescr(conn.getResponseMessage())
			.contentLength(conn.getHeaderField(Constants.CONTENT_LENGTH) == null ? null : Integer.parseInt(conn.getHeaderField(Constants.CONTENT_LENGTH)))
			.contentType(conn.getHeaderField(Constants.CONTENT_TYPE) == null ? null : conn.getHeaderField(Constants.CONTENT_TYPE).split(";", 0)[0])
			.rawHeaders(rawHeaders)
			.build();
		
		is = status == 200 ? conn.getInputStream() : conn.getErrorStream();
		
		if (is == null) {
			conn.disconnect();
			return answerData;
		}
		
		if ("application/octet-stream".equals(answerData.getContentType())) {
			final String raw = conn.getHeaderField("Content-Disposition");
			// raw = "attachment; filename=abc.jpg"
			final String randomFolder = "c:\\OPENTEXT\\temp\\" + UUID.randomUUID().toString();
			Files.createDirectories(Paths.get(randomFolder));
			String fileName;
			if (raw != null && raw.contains("UTF-8''")) {
				fileName = raw.split("UTF-8''")[1]; //getting value after '='
				fileName = URLDecoder.decode( fileName, "UTF-8" );
			} else if (raw != null && raw.contains("=")) {
				fileName = raw.split("=")[1]; //getting value after '='
				fileName = fileName.split(";")[0];//getting value before ';'
			} else {
				fileName = "tmp_file_name.bin";
			}
			fileName = fileName.replaceAll("[\\\\/:*?\"<>|]", "_");
			final String fullPath = "%s%s%s".formatted(randomFolder, "\\", fileName);
			answerData.setBody(fullPath);
			Files.copy(is, Paths.get(fullPath), StandardCopyOption.REPLACE_EXISTING);
		} else {
			
			final BufferedReader br = new BufferedReader(new InputStreamReader(is, Charset.forName(this.charset)));
			answerData.setBody(br.lines().collect(Collectors.joining()));
			br.close();
		}
		conn.disconnect();
		is.close();
		
		return answerData;
	}
	
	public Map<String, Object> call(
		String url, Map<String, String> headers, Map<String, String> textFields, Map<String, String> files){
		
		final BaseRestAnswer retVal = BaseRestAnswer
			.builder()
			.ok(true)
			.build();
		final StringWriter errors = new StringWriter();
		try {
		
			this.httpsPost(url, "utf-8", headers);
			// text fields
			textFields.entrySet().forEach(entry -> this.addFormField(entry.getKey(), entry.getValue()));
			// files
			for (Map.Entry<String, String> entry : files.entrySet()) {
				this.addFilePart(entry.getKey(), new File(entry.getValue()));
			}
			
			final AnswerData response = this.finish();
			if (Constants.logger.isLoggable(Level.INFO)) {
				Constants.logger.info("Response: %s".formatted(response));
			}
			retVal.setData(response);
		} catch (Exception e) {
			e.printStackTrace(new PrintWriter(errors));
			retVal.setOk(false);
			retVal.setErrMsg("Error: "+ e.getMessage());
			retVal.setFullTrace(e.toString());
		}
		
		return Utils.getMapResult(retVal);
	}
	
	public static void main(String[] args) {
		try {
			// Set header
			final Map<String, String> headers = new HashMap<>();
			headers.put("accept", "*/*");
			headers.put("X-API-KEY", "6e69ad8f-41f2-4736-a6a4-533a29838273");
			final HttpsPostMultipart multipart = new HttpsPostMultipart();
				
			multipart.httpsPost("https://tstweb27.kio.kz/api/info/f7c42a666228486eb3936414eb1ea015/print-form", "utf-8", headers);
			
			// Print result
			multipart.finish();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

}
