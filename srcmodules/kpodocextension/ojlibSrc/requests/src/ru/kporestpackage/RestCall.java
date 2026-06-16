
package ru.kporestpackage;

import java.net.ConnectException;
import java.net.HttpURLConnection;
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
import java.io.*;

import javax.net.ssl.HttpsURLConnection;
import javax.net.ssl.SNIHostName;
import javax.net.ssl.SNIServerName;
import javax.net.ssl.SSLContext;
import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocketFactory;

public class RestCall {
	
	private String boundary;
	private String charset;
	private PrintWriter writer;
	private String responseBody;
	private String contentType;
	private URLConnection conn;
	private OutputStream outputStream;
	private static final String LINE = "\r\n";
	private String type;
	private String protocol;
	private String randomFolder;
	private String uploadedFilePath;
	private String uploadDir;
	
	public void Request( String requestURL,
			String charset,
			Map<String, String> headers,
			String type,
			String contentType ) 
			throws IOException, NoSuchAlgorithmException, KeyManagementException {
		this.type = type;
		this.charset = charset;
		this.contentType = contentType;
		this.randomFolder = null;
		this.uploadedFilePath = null;
		boundary = UUID.randomUUID().toString();
		
		URL url = new URL(requestURL);
		String protocol = url.getProtocol();
		this.protocol = protocol;
		if( protocol.toLowerCase().equals( "https" ) ) {
			SSLParameters sslParameters = new SSLParameters();
			List<SNIServerName> sniHostNames = new ArrayList<SNIServerName>( 1 );
			sniHostNames.add( new SNIHostName( url.getHost() ) );
			sslParameters.setServerNames( sniHostNames );
			SSLContext context = null;
			context = SSLContext.getInstance( "TLSv1.2" );
			context.init( null, null, null) ;
			
			SSLSocketFactory wrappedSSLSocketFactory = new SSLSocketFactoryWrapper( context.getSocketFactory(), sslParameters );
			HttpsURLConnection.setDefaultSSLSocketFactory( wrappedSSLSocketFactory );
		}
		
		if( protocol.toLowerCase().equals( "https" ) ) {
			conn = ( HttpsURLConnection ) url.openConnection();
			( ( HttpsURLConnection ) conn ).setRequestMethod( type );
		}
		if( protocol.toLowerCase().equals( "http" ) ) {
			conn = ( HttpURLConnection ) url.openConnection();
			( ( HttpURLConnection ) conn ).setRequestMethod( type );
		}
		
		conn.setUseCaches( false );
		
		if( type.toUpperCase().equals( "POST" ) ) {
			conn.setDoOutput( true );	// indicates POST method
			conn.setDoInput( true );
			String ct = ( contentType == null || contentType.isEmpty() ) ? "multipart/form-data; charset=utf-8; boundary=" + boundary : contentType;
			conn.setRequestProperty( "Content-Type", ct );
		}
		if( type.toUpperCase().equals( "GET" ) ) {
			conn.setAllowUserInteraction(false);
			( ( HttpURLConnection ) conn ).setInstanceFollowRedirects( false );
			String ct = ( contentType == null || contentType.isEmpty() ) ? "application/x-www-form-urlencoded" : contentType;
			conn.setRequestProperty("Content-Type", ct ); 
			conn.setRequestProperty("charset", "utf-8");
		}
		if (headers != null && headers.size() > 0) {
			Iterator<String> it = headers.keySet().iterator();
			while (it.hasNext()) {
				String key = it.next();
				String value = headers.get( key );
				conn.setRequestProperty( key, value );
			}
		}
		if( type.toUpperCase().equals( "POST" ) ) {
			outputStream = conn.getOutputStream();
			writer = new PrintWriter(new OutputStreamWriter( outputStream, charset ), true );
		}
	}
	
	public Map<String, Object> call(
			String url,
			Map<String, String> headers,
			String type, 
			String contentType,
			Map<String, String> textFields,
			Map<String, String> files,
			String uploadDir) {
		
		this.uploadDir = uploadDir;
		Map<String, Object> retVal = new HashMap<>();
		retVal.put( "ok", true );
		retVal.put( "errMsg", null );
		retVal.put( "data", null );
		StringWriter errors = new StringWriter();
		try {
			
			this.Request( url, "utf-8", headers, type, contentType );
			// text fields
			if( textFields != null ) {
				for ( Map.Entry<String, String> entry : textFields.entrySet() ) {
					this.addFormField( entry.getKey(), entry.getValue() );
				}
			}
			// files
			if( files != null ) {
				for ( Map.Entry<String, String> entry : files.entrySet() ) {
					this.addFilePart( entry.getKey(), new File( entry.getValue() ) );
				}
			}
			
			Map<String, Object> response = this.finish();
			System.out.println( "Response: " + response );
			retVal.put( "data", response);
		} catch (ConnectException e) {
			e.printStackTrace( new PrintWriter( errors ) );
			retVal.put( "ok", false);
			retVal.put( "errMsg", "0: "+ e.getMessage() );
		} catch ( NoSuchAlgorithmException | KeyManagementException e ) {
			e.printStackTrace( new PrintWriter( errors ) );
			retVal.put( "ok", false );
			retVal.put( "errMsg", "1: "+ e.getMessage() );
		} catch ( MalformedURLException e ) {
			e.printStackTrace( new PrintWriter( errors ) );
			retVal.put( "ok", false );
			retVal.put( "errMsg", "2: "+ e.getMessage() );
		} catch (ProtocolException e) {
			e.printStackTrace( new PrintWriter( errors) );
			retVal.put( "ok", false );
			retVal.put( "errMsg", "3: "+ e.getMessage() );
		} catch (IOException e ) {
			e.printStackTrace( new PrintWriter( errors ) );
			retVal.put( "ok", false );
			retVal.put( "errMsg", "4: "+ e.getMessage() );
		}
		
		return retVal;
	}
	
	private void addFormField(String name, String value) {
		writer.append( "--" + boundary ).append( LINE );
		writer.append( "Content-Disposition: form-data; name=\"" + name + "\"" ).append( LINE );
		writer.append( "Content-Type: text/plain; charset=" + charset).append( LINE );
		writer.append( LINE );
		writer.append( value ).append( LINE );
		writer.flush();
	}
	
	private void addFilePart( String fieldName, File uploadFile )
			throws IOException {
		String fileName = uploadFile.getName();
		String ct = URLConnection.guessContentTypeFromName( fileName );
		writer.append( "--" + boundary ).append( LINE );
		writer.append( "Content-Disposition: form-data; name=\"" + fieldName + "\"; filename=\"" + fileName + "\"" ).append( LINE );
		writer.append( "Content-Type: " + ct ).append( LINE );
		writer.append( "Content-Transfer-Encoding: binary" ).append( LINE );
		writer.append( LINE );
		writer.flush();
		
		FileInputStream inputStream = new FileInputStream( uploadFile );
		byte[] buffer = new byte[ 4096 ];
		int bytesRead = -1;
		while ((bytesRead = inputStream.read( buffer ) ) != -1 ) {
			outputStream.write( buffer, 0, bytesRead );
		}
		outputStream.flush();
		inputStream.close();
		writer.append( LINE );
		writer.flush();
	}
	
	private Map<String, Object> finish() throws IOException {
		if( this.type.toUpperCase().equals( "POST" ) ) {
			writer.flush();
			writer.append( "--" + boundary + "--" ).append( LINE );
			writer.close();
		}
		
		InputStream is = null;
		Map<String, Object> rawHeaders = new HashMap<>();
		Map<String, Object> data = new HashMap<>();
		data.put( "code", null );
		data.put( "codeDescr", null );
		data.put( "body", null );
		data.put( "contentLength", null );
		data.put( "contentType", null );
		data.put( "rawHeaders", rawHeaders );
		
		int status = -1;
		if( this.protocol.toLowerCase().equals( "https" ) ) {
			status = ( ( HttpsURLConnection ) conn ).getResponseCode(); 
		}
		if( this.protocol.toLowerCase().equals( "http" ) ) {
			status = ( ( HttpURLConnection ) conn ).getResponseCode(); 
		}
		
		data.put( "code", status );
		if( this.protocol.toLowerCase().equals( "https" ) ) {
			data.put( "codeDescr", ( ( HttpsURLConnection ) conn ).getResponseMessage() );
		}
		if( this.protocol.toLowerCase().equals( "http" ) ) {
			data.put( "codeDescr", ( ( HttpURLConnection ) conn ).getResponseMessage() );
		}
		Map<String, List<String>> headerMap = conn.getHeaderFields();
		for ( String key : headerMap.keySet() ) {
			rawHeaders.put( key, headerMap.get( key ).get( 0 ) );
		}
		data.put("contentLength", conn.getHeaderField("Content-Length" ) == null ? null : Integer.parseInt( conn.getHeaderField( "Content-Length" ) ) );
		
		String ct = null;
		if( this.contentType == null || this.contentType.isEmpty() ) {
			ct = this.contentType;
		} else {
			ct = conn.getHeaderField( "Content-Type" ) == null ? null : conn.getHeaderField( "Content-Type" ).split( ";", 0 )[0];
		}

		data.put("contentType", ct );
		
		if ( status == 200 ) {
			is = (InputStream) conn.getInputStream();
		} else {
			if( this.protocol.toLowerCase().equals( "https" ) ) {
				is = (InputStream) ( ( HttpsURLConnection ) conn ).getErrorStream();
			}
			if( this.protocol.toLowerCase().equals( "http" ) ) {
				is = (InputStream) ( ( HttpURLConnection ) conn ).getErrorStream();
			}
		}
		
		if ( is == null ) {
			if( this.protocol.toLowerCase().equals( "https" ) ) {
				( ( HttpsURLConnection ) conn ).disconnect();
			}
			if( this.protocol.toLowerCase().equals( "http" ) ) {
				( ( HttpURLConnection ) conn ).disconnect();
			}
			return data;
		}
		
		if ( "application/octet-stream".equals( contentType ) ) {
			String raw = conn.getHeaderField( "Content-Disposition" );
			// raw = "attachment; filename=abc.jpg"
			this.randomFolder = uploadDir + UUID.randomUUID().toString();
			Files.createDirectories(Paths.get( this.randomFolder ) );
			String fileName;
			if(raw != null && raw.indexOf( "UTF-8''" ) != -1) {
				fileName = raw.split( "UTF-8''" )[ 1 ]; //getting value after '='
				fileName = URLDecoder.decode( fileName, "UTF-8" );
			} else if( raw != null && raw.indexOf( "=" ) != -1 ) {
				fileName = raw.split( "=" )[ 1 ]; //getting value after '='
				fileName = fileName.split( ";" )[ 0 ]; //getting value before ';'
			} else {
				fileName = "tmp_file_name.bin";
			}
			fileName = fileName.replaceAll("[\\W]&&[^.]","_");
			fileName = fileName.replaceAll( "\"", "" );
			this.uploadedFilePath = this.randomFolder + "/" + fileName;
			data.put( "body", this.uploadedFilePath );
			Files.copy(is, Paths.get( this.uploadedFilePath ), StandardCopyOption.REPLACE_EXISTING );
		} else {
			
			BufferedReader br = new BufferedReader( new InputStreamReader( is, Charset.forName( this.charset ) ) );
			responseBody = br.lines().collect( Collectors.joining() );
			data.put("body", responseBody);
			br.close();
		}
		
		if( this.protocol.toLowerCase().equals( "https" ) ) {
			( ( HttpsURLConnection ) conn ).disconnect();
		}
		if( this.protocol.toLowerCase().equals( "http" ) ) {
			( ( HttpURLConnection ) conn ).disconnect();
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
	
	public static void main(String args[]) throws Exception  {
		/*
		RestCall r = new RestCall();
		String authStr = "KIOAKSAI\\OrgChartService" + ":" + "^g!WzHF8unRHokT*@81q7]5cv";
		String authEncoded = "Basic " + Base64.getUrlEncoder().encodeToString(authStr.getBytes());
		
		r.call("https://orgcharttst/Int/GetUserById/100000006", authEncoded);
		System.out.println(r.call("https://orgcharttst/Int/GetUserById/100000006", authEncoded));
        */
		
		//RestCall r = new RestCall();
		//Map<String, String> headers = new HashMap<>();
	 	//headers.put("accept", "*/*");
		//headers.put("X-API-KEY", "6e69ad8f-41f2-4736-a6a4-533a29838273");
		//Map result = r.call("https://tstweb27.kio.kz:5001/api/info/a231f786-29e7-4dac-9104-b422b3693813/qr", headers);
		//Map result = r.call("https://tstweb27.kio.kz:5001/api/info/ccde75382d1c4c8aaf94c6185a4ea75d/signers", headers);
		//Map result = r.call("https://tstweb27.kio.kz:443/wordtemplatemanager/Action/ParsePDFInvoices1?sessionID=2ab1a025-8d1a-4258-b3d5-f549b5171437&dataID=8898637&parentID=8898638", 
		//		headers);	
		
		//System.out.println(result);
	}
}