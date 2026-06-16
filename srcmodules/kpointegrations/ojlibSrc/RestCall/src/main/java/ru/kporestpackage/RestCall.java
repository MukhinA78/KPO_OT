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
import java.net.HttpURLConnection;
import java.net.MalformedURLException;
import java.net.ProtocolException;
import java.net.URL;
import java.net.URLConnection;
import java.net.URLDecoder;
import java.nio.charset.Charset;
import java.nio.file.CopyOption;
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

public class RestCall {
	
	private String boundary;
	
	private String charset;
	
	private PrintWriter writer;
	
	private String contentType;
	
	private URLConnection conn;
	
	private OutputStream outputStream;	
	
	private String type;
	
	private String protocol;
	
	private String randomFolder;
	
	private String uploadedFilePath;
	
	private String uploadDir;
	
	public void Request(String requestURL, String charset, Map<String, String> headers, String type, String contentType) throws IOException, NoSuchAlgorithmException, KeyManagementException {
		this.type = type;
		this.charset = charset;
		this.contentType = contentType;
		this.randomFolder = null;
		this.uploadedFilePath = null;
		this.boundary = UUID.randomUUID().toString();
		final URL url = new URL(requestURL);
		
		this.protocol = url.getProtocol();
		if (Constants.HTTPS.equalsIgnoreCase(this.protocol)) {
			
			SSLParameters sslParameters = new SSLParameters();
			List<SNIServerName> sniHostNames = new ArrayList<>(1);
			sniHostNames.add(new SNIHostName(url.getHost()));
			sslParameters.setServerNames(sniHostNames);
			SSLContext context = null;
			context = SSLContext.getInstance("TLSv1.2");
			context.init(null, null, null);
			SSLSocketFactory wrappedSSLSocketFactory = new SSLSocketFactoryWrapper(context.getSocketFactory(), sslParameters);
			HttpsURLConnection.setDefaultSSLSocketFactory(wrappedSSLSocketFactory);
		} 
		
		if (protocol.equalsIgnoreCase(Constants.HTTPS)) {
			this.conn = url.openConnection();
			((HttpsURLConnection)this.conn).setRequestMethod(type);
		}
		
		if (protocol.equalsIgnoreCase(Constants.HTTPS)) {
			this.conn = url.openConnection();
			((HttpURLConnection)this.conn).setRequestMethod(type);
		}
		
		this.conn.setUseCaches(false);
		if (type.equalsIgnoreCase(Constants.POST)) {
			this.conn.setDoOutput(true);
			this.conn.setDoInput(true);
			final String ct = (contentType == null || contentType.isEmpty()) ? ("multipart/form-data; charset=utf-8; boundary=" + this.boundary) : contentType;
			this.conn.setRequestProperty(Constants.CONTENT_TYPE, ct);
		} 
		if (type.equalsIgnoreCase(Constants.GET)) {
			this.conn.setAllowUserInteraction(false);
			((HttpURLConnection)this.conn).setInstanceFollowRedirects(false);
			final String ct = (contentType == null || contentType.isEmpty()) ? "application/x-www-form-urlencoded" : contentType;
			this.conn.setRequestProperty(Constants.CONTENT_TYPE, ct);
			this.conn.setRequestProperty("charset", "utf-8");
		} 
		if (headers != null && headers.size() > 0) {
			
			final Iterator<String> it = headers.keySet().iterator();
			while (it.hasNext()) {
				
				final String key = it.next();
				final String value = headers.get(key);
				this.conn.setRequestProperty(key, value);
			} 
		} 
		if (!type.equalsIgnoreCase(Constants.POST)) {
			
			return;
		}
		this.outputStream = this.conn.getOutputStream();
		this.writer = new PrintWriter(new OutputStreamWriter(this.outputStream, charset), true); 
	}
	
	public Map<String, Object> call(String url, Map<String, String> headers, String type, String contentType, Map<String, String> textFields, Map<String, String> files, String uploadDir) {
		
		this.uploadDir = uploadDir;
		Map<String, Object> retVal = new HashMap<>();
		retVal.put(Constants.OK, Boolean.valueOf(true));
		retVal.put(Constants.ERR_MSG, null);
		retVal.put(Constants.DATA, null);
		StringWriter errors = new StringWriter();
		try {
			Request(url, "utf-8", headers, type, contentType);
			if (textFields != null) {
				
				textFields.entrySet().forEach(entry -> addFormField(entry.getKey(), entry.getValue()));
			}
			if (files != null) {
				for (Map.Entry<String, String> entry : files.entrySet()) {
					
					addFilePart(entry.getKey(), new File(entry.getValue()));
				}
			}
			
			Map<String, Object> response = finish();
			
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
	
	private void addFormField(String name, String value) {
		this.writer.append("--" + this.boundary).append(Constants.LINE);
		this.writer.append("Content-Disposition: form-data; name=\"" + name + "\"").append(Constants.LINE);
		this.writer.append("Content-Type: text/plain; charset=" + this.charset).append(Constants.LINE);
		this.writer.append(Constants.LINE);
		this.writer.append(value).append(Constants.LINE);
		this.writer.flush();
	}
	
	private void addFilePart(String fieldName, File uploadFile) throws IOException {
		
		String fileName = uploadFile.getName();
		String ct = URLConnection.guessContentTypeFromName(fileName);
		this.writer.append("--" + this.boundary).append(Constants.LINE);
		this.writer.append("Content-Disposition: form-data; name=\"" + fieldName + "\"; filename=\"" + fileName + "\"").append(Constants.LINE);
		this.writer.append("Content-Type: " + ct).append(Constants.LINE);
		this.writer.append("Content-Transfer-Encoding: binary").append(Constants.LINE);
		this.writer.append(Constants.LINE);
		this.writer.flush();
		try (FileInputStream inputStream = new FileInputStream(uploadFile);){
			byte[] buffer = new byte[4096];
			int bytesRead = -1;
			while ((bytesRead = inputStream.read(buffer)) != -1) {
				
				this.outputStream.write(buffer, 0, bytesRead);
			}
			this.outputStream.flush();
			this.writer.append(Constants.LINE);
			this.writer.flush();
		}
	}
	
	private Map<String, Object> finish() throws IOException {
		if (this.type.equalsIgnoreCase(Constants.POST)) {
			this.writer.flush();
			this.writer.append("--" + this.boundary + "--").append(Constants.LINE);
			this.writer.close();
		} 
		InputStream is = null;
		final Map<String, Object> rawHeaders = new HashMap<>();
		final Map<String, Object> data = new HashMap<>();
		data.put("code", null);
		data.put(Constants.CODE_DESCR, null);
		data.put("body", null);
		data.put("contentLength", null);
		data.put("contentType", null);
		data.put("rawHeaders", rawHeaders);
		int status = -1;
		if (this.protocol.equalsIgnoreCase(Constants.HTTPS)) {
			
			status = ((HttpsURLConnection)this.conn).getResponseCode();
		}
		if (this.protocol.equalsIgnoreCase(Constants.HTTP)) {
			
			status = ((HttpURLConnection)this.conn).getResponseCode();
		}
		data.put("code", Integer.valueOf(status));
		if (this.protocol.equalsIgnoreCase(Constants.HTTPS)) {
			
			data.put(Constants.CODE_DESCR, ((HttpsURLConnection)this.conn).getResponseMessage());
		}
		if (this.protocol.equalsIgnoreCase(Constants.HTTP)) {
			
			data.put(Constants.CODE_DESCR, ((HttpURLConnection)this.conn).getResponseMessage());
		}
		Map<String, List<String>> headerMap = this.conn.getHeaderFields();
		headerMap.keySet().forEach(key -> rawHeaders.put(key, ((List<?>) headerMap.get(key)).get(0)));
		data.put("contentLength", (this.conn.getHeaderField("Content-Length") == null) ? null : Integer.valueOf(Integer.parseInt(this.conn.getHeaderField("Content-Length"))));
		String ct = null;
		if (this.contentType == null || this.contentType.isEmpty()) {
			ct = this.contentType;
		} else {
			ct = (this.conn.getHeaderField(Constants.CONTENT_TYPE) == null) ? null : this.conn.getHeaderField(Constants.CONTENT_TYPE).split(";", 0)[0];
		} 
		data.put(Constants.CONTENT_TYPE, ct);
		if (status == 200) {
			
			is = this.conn.getInputStream();
		} else {
			
			if (this.protocol.equalsIgnoreCase(Constants.HTTPS)) {
				
				is = ((HttpsURLConnection)this.conn).getErrorStream();
			}
			if (this.protocol.equalsIgnoreCase(Constants.HTTP)) {
				
				is = ((HttpURLConnection)this.conn).getErrorStream();
			}
		}
		
		if (is == null) {
			
			if (this.protocol.equalsIgnoreCase(Constants.HTTPS)) {
				
				((HttpsURLConnection)this.conn).disconnect();
			}
			if (this.protocol.equalsIgnoreCase(Constants.HTTP)) {
				
				((HttpURLConnection)this.conn).disconnect();
			}
			return data;
		} 
		if ("application/octet-stream".equals(this.contentType)) {
			
			String raw = this.conn.getHeaderField("Content-Disposition");
			this.randomFolder = String.valueOf(this.uploadDir) + UUID.randomUUID().toString();
			Files.createDirectories(Paths.get(this.randomFolder));
			String fileName;
			if (raw != null && raw.indexOf("UTF-8''") != -1) {
				fileName = raw.split("UTF-8''")[1];
				fileName = URLDecoder.decode(fileName, "UTF-8");
			} else if (raw != null && raw.indexOf("=") != -1) {
				fileName = raw.split("=")[1];
				fileName = fileName.split(";")[0];
			} else {
				fileName = "tmp_file_name.bin";
			} 
			fileName = fileName.replaceAll("[\\W]&&[^.]", "_");
			fileName = fileName.replace("\"", "");
			this.uploadedFilePath = String.valueOf(this.randomFolder) + File.separator + fileName;
			data.put("body", this.uploadedFilePath);
			final CopyOption[] copyOption = new CopyOption[] { StandardCopyOption.REPLACE_EXISTING };
			Files.copy(is, Paths.get(this.uploadedFilePath), copyOption);
		} else {
			BufferedReader br = new BufferedReader(new InputStreamReader(is, Charset.forName(this.charset)));
			String responseBody = br.lines().collect(Collectors.joining());
			data.put("body", responseBody);
			br.close();
		} 
		if (this.protocol.equalsIgnoreCase(Constants.HTTPS)) {
			((HttpsURLConnection)this.conn).disconnect();
		}
		
		if (this.protocol.equalsIgnoreCase(Constants.HTTP)) {
			
			((HttpURLConnection)this.conn).disconnect();
		}
		is.close();
		return data;
	}
	
	public String getUploadedFilePath() {
		return this.uploadedFilePath;
	}
	
	public String getUploadedRandomFolder() {
		return this.randomFolder;
	}
	
	public static void main(String[] args) throws Exception {
		/**
		 * 
		 */
	}
}
