
package ru.kpopackage;

import java.net.MalformedURLException;
import java.net.ProtocolException;
import java.net.URL;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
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
import java.io.*;

import javax.net.ssl.HttpsURLConnection;
import javax.net.ssl.SNIHostName;
import javax.net.ssl.SNIServerName;
import javax.net.ssl.SSLContext;
import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocketFactory;

import ru.kpopackage.persistance.AnswerData;
import ru.kpopackage.persistance.BaseRestAnswer;

public class RestCall {
	
	public static String sayMeow(int count) {
		
		final StringBuilder bld = new StringBuilder(count);
		for (int i = 0; i < count; i++) {
			bld.append("Meow ");
		}
		return  bld.toString();
	}
	
	public String text(String httpsURL, String login, String password) {
		
		return httpsURL + login + password;
	}
	
	public String call( String httpsURL, String auth ) {
		
		String inputLine = "";
		final StringBuilder result = new StringBuilder();
		final StringWriter errors = new StringWriter();
		
		try {
			
			final URL myUrl = new URL(null, httpsURL);
			
			final SSLParameters sslParameters = new SSLParameters();
			final List<SNIServerName> sniHostNames = new ArrayList<>(1);
			sniHostNames.add(new SNIHostName(myUrl.getHost()));
			sslParameters.setServerNames(sniHostNames);
			SSLContext context = null;
			
			context = SSLContext.getInstance(Constants.TLS_V);
			context.init(null, null, null);
			
			final SSLSocketFactory wrappedSSLSocketFactory = new SSLSocketFactoryWrapper(context.getSocketFactory(), sslParameters);
			HttpsURLConnection.setDefaultSSLSocketFactory(wrappedSSLSocketFactory);
			
			final HttpsURLConnection conn = (HttpsURLConnection)myUrl.openConnection();
			
			conn.setRequestMethod(Constants.GET);
			conn.setDoOutput(true);
			conn.setRequestProperty(Constants.AUTHORIZATION, auth);	
			
			try(InputStream is = conn.getInputStream(); InputStreamReader isr = new InputStreamReader(is)) {
				
				final BufferedReader br = new BufferedReader(isr);
				
				while ((inputLine = br.readLine()) != null) {
					result.append(inputLine);
				}
				br.close();
			}
		} catch (NoSuchAlgorithmException | KeyManagementException e) {
			e.printStackTrace(new PrintWriter(errors));
			return "0:"+ errors.toString();
		} catch (MalformedURLException e) {
			e.printStackTrace(new PrintWriter(errors));
			return "1:"+ errors.toString();
		} catch (ProtocolException e) {
			e.printStackTrace(new PrintWriter(errors));
			return "2:"+ errors.toString();
		} catch (IOException e) {
			e.printStackTrace(new PrintWriter(errors));
			return "3:"+ errors.toString();
		}
		return result.toString();
	}
	
	public Map<String, Object> call( String httpsURL, Map<String, String> headers ) {
		
		final StringWriter errors = new StringWriter();
		final AnswerData answerData = AnswerData
			.builder()
			.rawHeaders(new HashMap<>())
			.build();
		try {
			
			final URL myUrl = new URL(null, httpsURL);
			final SSLParameters sslParameters = new SSLParameters();
			final List<SNIServerName> sniHostNames = new ArrayList<>(1);
			sniHostNames.add(new SNIHostName(myUrl.getHost()));
			sslParameters.setServerNames(sniHostNames);
			SSLContext context = null;
			context = SSLContext.getInstance(Constants.TLS_V);
			context.init(null, null, null);
			
			final SSLSocketFactory wrappedSSLSocketFactory = new SSLSocketFactoryWrapper(context.getSocketFactory(), sslParameters);
			HttpsURLConnection.setDefaultSSLSocketFactory(wrappedSSLSocketFactory);
			final HttpsURLConnection conn = (HttpsURLConnection)myUrl.openConnection();
			
			conn.setRequestMethod(Constants.GET);
			conn.setDoOutput(true);
			
			setRequestProperties(conn, headers);
			
			InputStream is = null;
			final int status = conn.getResponseCode();
			answerData.setCode(status);
			answerData.setCodeDescr(conn.getResponseMessage());
			final Map<String, List<String>> headerMap = conn.getHeaderFields();
			headerMap.keySet().forEach(key -> answerData.getRawHeaders().put(key, headerMap.get(key).get(0)));
			answerData.setContentLength(conn.getHeaderField(Constants.CONTENT_LENGTH) == null ? null : Integer.parseInt(conn.getHeaderField(Constants.CONTENT_LENGTH)));
			final String contentType = conn.getHeaderField(Constants.CONTENT_TYPE) == null ? null : conn.getHeaderField(Constants.CONTENT_TYPE).split(";", 0)[0];
			answerData.setContentType(contentType);
			
			is = status == 200 ? conn.getInputStream() : conn.getErrorStream();
			
			if (is == null) {
				
				conn.disconnect();
				return Utils.getMapResult(BaseRestAnswer
					.builder()
					.ok(true)
					.errMsg("")
					.fullTrace("")
					.data(answerData)
					.build());
			}
			
			if ("application/octet-stream".equals(contentType)) {
				final String raw = conn.getHeaderField(Constants.CONTENT_DISPOSITION);
				// raw = "attachment; filename=abc.jpg"
				final String randomFolder = "c:\\OPENTEXT\\temp\\%s".formatted(UUID.randomUUID().toString());
				Files.createDirectories(Paths.get(randomFolder));
				String fileName;
				if(raw != null && raw.contains("UTF-8''")) {
					fileName = raw.split("UTF-8''")[1]; //getting value after '='
					fileName = URLDecoder.decode( fileName, "UTF-8" );
				} else if(raw != null && raw.contains("=")) {
					fileName = raw.split("=")[1]; //getting value after '='
					fileName = fileName.split(";")[0];//getting value before ';'
				} else {
					fileName = "tmp_file_name.bin";
				}
				fileName = fileName.replaceAll("[\\\\/:*?\"<>|]", "_");
				final String fullPath = "%s%s%s".formatted(randomFolder, "\\", fileName);
				answerData.setBody(fullPath);
				final CopyOption[] copyOption = new CopyOption[] { StandardCopyOption.REPLACE_EXISTING };
				Files.copy(is, Paths.get(fullPath), copyOption);
			} else {
				
				final BufferedReader br = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8));
				final String responseBody = br.lines().collect(Collectors.joining());
				answerData.setBody(responseBody);
				br.close();
			}
			conn.disconnect();
			is.close();
		} catch (Exception e) {
			e.printStackTrace(new PrintWriter(errors));
			return Utils.getMapResult(BaseRestAnswer
				.builder()
				.ok(false)
				.errMsg("Error: "+ e.getMessage())
				.fullTrace(e.toString())
				.build());
		}
		return Utils.getMapResult(BaseRestAnswer
			.builder()
			.ok(true)
			.errMsg("")
			.fullTrace("")
			.data(answerData)
			.build());
	}
	
	private static void setRequestProperties(HttpsURLConnection conn, Map<String, String> headers) {
		
		if (!(headers != null && headers.size() > 0)) {
			return;
		}
		final Iterator<String> it = headers.keySet().iterator();
		while (it.hasNext()) {
			
			final String key = it.next();
			final String value = headers.get(key);
			conn.setRequestProperty(key, value);
		}
	}
	
	public static void main(String[] args) {
		
		final RestCall r = new RestCall();
		final Map<String, String> headers = new HashMap<>();
		r.call("https://tstweb27.kio.kz:443/wordtemplatemanager/Action/ParsePDFInvoices1?sessionID=2ab1a025-8d1a-4258-b3d5-f549b5171437&dataID=8898637&parentID=8898638", 
				headers);
	}
}