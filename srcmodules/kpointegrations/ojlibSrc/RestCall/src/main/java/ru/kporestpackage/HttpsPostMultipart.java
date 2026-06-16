package ru.kporestpackage;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.io.OutputStreamWriter;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.net.ConnectException;
import java.net.MalformedURLException;
import java.net.ProtocolException;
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
import java.util.stream.Collectors;
import javax.net.ssl.HttpsURLConnection;
import javax.net.ssl.SNIHostName;
import javax.net.ssl.SNIServerName;
import javax.net.ssl.SSLContext;
import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocketFactory;

import ru.kpopackage.Constants;

public class HttpsPostMultipart {
	private String boundary;
	
	private HttpsURLConnection conn;
	
	private String charset;
	
	private OutputStream outputStream;
	
	private PrintWriter writer;
	
	public static String sayMeow(int count) {
		
		String ret = "";
		for (int i = 0; i < count; i++) {
			
			ret = String.valueOf(ret) + "Meow ";
		}
		return ret;
	}
	
	public void HttpsPost(String requestURL, String charset, Map<String, String> headers)
			throws IOException, NoSuchAlgorithmException, KeyManagementException {
		
		this.charset = charset;
		this.boundary = UUID.randomUUID().toString();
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
		this.conn = (HttpsURLConnection)url.openConnection();
		this.conn.setRequestMethod(Constants.POST);
		this.conn.setUseCaches(false);
		this.conn.setDoOutput(true);
		this.conn.setDoInput(true);
		final String contentType = "multipart/form-data; charset=utf-8; boundary=" + this.boundary;
		this.conn.setRequestProperty(Constants.CONTENT_TYPE, contentType);
		if (headers != null && headers.size() > 0) {
			
			final Iterator<String> it = headers.keySet().iterator();
			while (it.hasNext()) {
				
				final String key = it.next();
				final String value = headers.get(key);
				this.conn.setRequestProperty(key, value);
			} 
		} 
		this.outputStream = this.conn.getOutputStream();
		this.writer = new PrintWriter(new OutputStreamWriter(this.outputStream, charset), true);
	}
	
	public void addFormField(String name, String value) {
		this.writer.append("--" + this.boundary).append(Constants.LINE);
		this.writer.append("Content-Disposition: form-data; name=\"" + name + "\"").append(Constants.LINE);
		this.writer.append("Content-Type: text/plain; charset=" + this.charset).append(Constants.LINE);
		this.writer.append(Constants.LINE);
		this.writer.append(value).append(Constants.LINE);
		this.writer.flush();
	}
	
	public void addFilePart(String fieldName, File uploadFile) throws IOException {
		
		final String fileName = uploadFile.getName();
		this.writer.append("--" + this.boundary).append(Constants.LINE);
		this.writer.append("Content-Disposition: form-data; name=\"" + fieldName + "\"; filename=\"" + fileName + "\"").append(Constants.LINE);
		this.writer.append("Content-Type: " + URLConnection.guessContentTypeFromName(fileName)).append(Constants.LINE);
		this.writer.append("Content-Transfer-Encoding: binary").append(Constants.LINE);
		this.writer.append(Constants.LINE);
		this.writer.flush();
		
		try (FileInputStream inputStream = new FileInputStream(uploadFile);) {
			
			final byte[] buffer = new byte[4096];
			int bytesRead = -1;
			while ((bytesRead = inputStream.read(buffer)) != -1) {
				this.outputStream.write(buffer, 0, bytesRead);
			}
			this.outputStream.flush();
			this.writer.append(Constants.LINE);
			this.writer.flush();
		}
	}
	
	public Map<String, Object> finish() throws IOException {
		this.writer.flush();
		this.writer.append("--" + this.boundary + "--").append(Constants.LINE);
		this.writer.close();
		InputStream is = null;
		final Map<Object, Object> rawHeaders = new HashMap<>();
		final Map<String, Object> data = new HashMap<>();
		data.put("code", null);
		data.put("codeDescr", null);
		data.put("body", null);
		data.put("contentLength", null);
		data.put("contentType", null);
		data.put("rawHeaders", rawHeaders);
		final int status = this.conn.getResponseCode();
		data.put("code", Integer.valueOf(status));
		data.put("codeDescr", this.conn.getResponseMessage());
		final Map<String, List<String>> headerMap = this.conn.getHeaderFields();
		headerMap.keySet().forEach(key -> rawHeaders.put(key, ((List<?>) headerMap.get(key)).get(0)));
		data.put("contentLength", (this.conn.getHeaderField("Content-Length") == null) ? null : Integer.valueOf(Integer.parseInt(this.conn.getHeaderField("Content-Length"))));
		final String contentType = (this.conn.getHeaderField("Content-Type") == null) ? null : this.conn.getHeaderField("Content-Type").split(";", 0)[0];
		data.put("contentType", contentType);
		
		is = status == 200 ? this.conn.getInputStream() : this.conn.getErrorStream(); 
		if (is == null) {
			
			this.conn.disconnect();
			return data;
		} 
		if ("application/octet-stream".equals(contentType)) {
			final String raw = this.conn.getHeaderField("Content-Disposition");
			final String randomFolder = "c:\\OPENTEXT\\temp\\" + UUID.randomUUID().toString();
			Files.createDirectories(Paths.get(randomFolder));
			String fileName;
			if (raw != null && raw.contains("UTF-8''")) {
				fileName = raw.split("UTF-8''")[1];
				fileName = URLDecoder.decode(fileName, "UTF-8");
			} else if (raw != null && raw.contains("=")) {
				fileName = raw.split("=")[1];
				fileName = fileName.split(";")[0];
			} else {
				fileName = "tmp_file_name.bin";
			}
			
			fileName = fileName.replaceAll("[\\\\/:*?\"<>|]", "_");
			final String fullPath = String.valueOf(randomFolder) + File.separator + fileName;
			data.put(Constants.BODY, fullPath);
			Files.copy(is, Paths.get(fullPath), StandardCopyOption.REPLACE_EXISTING);
		} else {
			
			final BufferedReader br = new BufferedReader(new InputStreamReader(is, Charset.forName(this.charset)));
			final String responseBody = br.lines().collect(Collectors.joining());
			data.put(Constants.BODY, responseBody);
			br.close();
		} 
		this.conn.disconnect();
		is.close();
		return data;
	}
	
	public Map<String, Object> call(String url, Map<String, String> headers, Map<String, String> textFields, Map<String, String> files) {
		
		final Map<String, Object> retVal = new HashMap<>();
		retVal.put(Constants.OK, Boolean.valueOf(true));
		retVal.put(Constants.ERR_MSG, null);
		retVal.put(Constants.DATA, null);
		final StringWriter errors = new StringWriter();
		try {
			HttpsPost(url, "utf-8", headers);
			textFields.entrySet().forEach(entry -> addFormField(entry.getKey(), entry.getValue()));
			for (Map.Entry<String, String> entry : files.entrySet()) {
				
				addFilePart(entry.getKey(), new File(entry.getValue()));
			}
			
			final Map<String, Object> response = finish();
			retVal.put(Constants.DATA, response);
		} catch (ConnectException e) {
			e.printStackTrace(new PrintWriter(errors));
			retVal.put(Constants.OK, Boolean.valueOf(false));
			retVal.put(Constants.ERR_MSG, "0: " + e.getMessage());
		} catch (NoSuchAlgorithmException|KeyManagementException e) {
			e.printStackTrace(new PrintWriter(errors));
			retVal.put(Constants.OK, Boolean.valueOf(false));
			retVal.put(Constants.ERR_MSG, "1: " + e.getMessage());
		} catch (MalformedURLException e) {
			e.printStackTrace(new PrintWriter(errors));
			retVal.put(Constants.OK, Boolean.valueOf(false));
			retVal.put(Constants.ERR_MSG, "2: " + e.getMessage());
		} catch (ProtocolException e) {
			e.printStackTrace(new PrintWriter(errors));
			retVal.put(Constants.OK, Boolean.valueOf(false));
			retVal.put(Constants.ERR_MSG, "3: " + e.getMessage());
		} catch (IOException e) {
			e.printStackTrace(new PrintWriter(errors));
			retVal.put(Constants.OK, Boolean.valueOf(false));
			retVal.put(Constants.ERR_MSG, "4: " + e.getMessage());
		} 
		return retVal;
	}
	
	public static void main(String[] args) {
		try {
			final Map<String, String> headers = new HashMap<>();
			headers.put("accept", "*/*");
			headers.put("X-API-KEY", "6e69ad8f-41f2-4736-a6a4-533a29838273");
			final HttpsPostMultipart multipart = new HttpsPostMultipart();
			multipart.HttpsPost("https://tstweb27.kio.kz/api/info/f7c42a666228486eb3936414eb1ea015/print-form", "utf-8", headers);
			final String path = "e:%stmp%seds%sTest Test Test.pdf".formatted(File.separator, File.separator, File.separator);
			multipart.addFilePart("SourceFile", new File(path));
			final Map<String, Object> response = multipart.finish();
			final String msg = "Response: %s".formatted(response);
			Constants.logger.info(msg);
			
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
}
