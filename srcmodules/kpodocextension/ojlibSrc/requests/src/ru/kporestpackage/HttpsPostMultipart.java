package ru.kporestpackage;
import java.io.*;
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

import javax.net.ssl.HttpsURLConnection;
import javax.net.ssl.SNIHostName;
import javax.net.ssl.SNIServerName;
import javax.net.ssl.SSLContext;
import javax.net.ssl.SSLParameters;
import javax.net.ssl.SSLSocketFactory;

public class HttpsPostMultipart {
	
	private String boundary;
    private static final String LINE = "\r\n";
    private HttpsURLConnection conn;
    private String charset;
    private OutputStream outputStream;
    private PrintWriter writer;
    private String responseBody;
    
    
    public static String sayMeow(int count) {
        String ret = "";
        for (int i = 0; i < count; i++) {
            ret += "Meow ";
        }
        return ret;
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
    public void HttpsPost(String requestURL, String charset, Map<String, String> headers) throws IOException, NoSuchAlgorithmException, KeyManagementException {
        this.charset = charset;
        boundary = UUID.randomUUID().toString();
      
        URL url = new URL(requestURL);
        
        SSLParameters sslParameters = new SSLParameters();
		List<SNIServerName> sniHostNames = new ArrayList<SNIServerName>(1);
		sniHostNames.add(new SNIHostName(url.getHost()));
		sslParameters.setServerNames(sniHostNames);
		SSLContext context = null;
		context = SSLContext.getInstance("TLSv1.2");
		context.init(null, null, null);
		
		SSLSocketFactory wrappedSSLSocketFactory = new SSLSocketFactoryWrapper(context.getSocketFactory(), sslParameters);
		HttpsURLConnection.setDefaultSSLSocketFactory(wrappedSSLSocketFactory);
 
        conn = (HttpsURLConnection) url.openConnection();
        conn.setRequestMethod("POST");
        conn.setUseCaches(false);
        conn.setDoOutput(true);    // indicates POST method
        conn.setDoInput(true);
        String contentType = "multipart/form-data; charset=utf-8; boundary=" + boundary;
        conn.setRequestProperty("Content-Type", contentType);
     
        if (headers != null && headers.size() > 0) {
            Iterator<String> it = headers.keySet().iterator();
            while (it.hasNext()) {
                String key = it.next();
                String value = headers.get(key);
                conn.setRequestProperty(key, value);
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
        writer.append("--" + boundary).append(LINE);
        writer.append("Content-Disposition: form-data; name=\"" + name + "\"").append(LINE);
        writer.append("Content-Type: text/plain; charset=" + charset).append(LINE);
        writer.append(LINE);
        writer.append(value).append(LINE);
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
        String fileName = uploadFile.getName();
        writer.append("--" + boundary).append(LINE);
        writer.append("Content-Disposition: form-data; name=\"" + fieldName + "\"; filename=\"" + fileName + "\"").append(LINE);
        writer.append("Content-Type: " + URLConnection.guessContentTypeFromName(fileName)).append(LINE);
        writer.append("Content-Transfer-Encoding: binary").append(LINE);
        writer.append(LINE);
        writer.flush();

        FileInputStream inputStream = new FileInputStream(uploadFile);
        byte[] buffer = new byte[4096];
        int bytesRead = -1;
        while ((bytesRead = inputStream.read(buffer)) != -1) {
            outputStream.write(buffer, 0, bytesRead);
        }
        outputStream.flush();
        inputStream.close();
        writer.append(LINE);
        writer.flush();
    }

    /**
     * Completes the request and receives response from the server.
     *
     * @return String as response in case the server returned
     * status OK, otherwise an exception is thrown.
     * @throws IOException
     */
    public Map<String, Object> finish() throws IOException {

        writer.flush();
        writer.append("--" + boundary + "--").append(LINE);
        writer.close();
        InputStream is = null;
        Map rawHeaders = new HashMap<>();
		Map data = new HashMap<>();
		data.put("code", null);
        data.put("codeDescr", null);
        data.put("body", null);
        data.put("contentLength", null);
        data.put("contentType", null);
        data.put("rawHeaders", rawHeaders);
        
        
        
        
        int status = conn.getResponseCode(); 
        
        data.put("code", status);
        data.put("codeDescr", conn.getResponseMessage());
        Map<String, List<String>> headerMap = conn.getHeaderFields();
        for (String key : headerMap.keySet()) {
        	rawHeaders.put(key, headerMap.get(key).get(0));
        }
        data.put("contentLength", conn.getHeaderField("Content-Length") == null ? null : Integer.parseInt(conn.getHeaderField("Content-Length")));
        String contentType = conn.getHeaderField("Content-Type") == null ? null : conn.getHeaderField("Content-Type").split(";", 0)[0];
        data.put("contentType", contentType);
        
        if (status == 200) {
        	is = (InputStream) conn.getInputStream();
        } else {
        	is = (InputStream) conn.getErrorStream();
        }
        
        if (is == null) {
        	conn.disconnect();
        	return data;
        }
        
        if ("application/octet-stream".equals(contentType)) {
        	String raw = conn.getHeaderField("Content-Disposition");
        	// raw = "attachment; filename=abc.jpg"
        	String randomFolder = "c:\\OPENTEXT\\temp\\" + UUID.randomUUID().toString();
        	Files.createDirectories(Paths.get(randomFolder));
        	String fileName;
        	if(raw != null && raw.indexOf("UTF-8''") != -1) {
        		fileName = raw.split("UTF-8''")[1]; //getting value after '='
        		fileName = URLDecoder.decode( fileName, "UTF-8" );
        	} else if(raw != null && raw.indexOf("=") != -1) {
	        	fileName = raw.split("=")[1]; //getting value after '='
	        	fileName = fileName.split(";")[0];//getting value before ';'
        	} else {
        		fileName = "tmp_file_name.bin";
        	}
        	fileName = fileName.replaceAll("[\\\\/:*?\"<>|]", "_");
        	String fullPath = randomFolder + "\\" + fileName;
        	data.put("body", fullPath);
        	Files.copy(is, Paths.get(fullPath), StandardCopyOption.REPLACE_EXISTING);
        } else {
        	                
	        BufferedReader br = new BufferedReader(new InputStreamReader(is, Charset.forName(this.charset)));
	        responseBody = br.lines().collect(Collectors.joining());
	        data.put("body", responseBody);
	        br.close();   
        }
        conn.disconnect();
        is.close();
        
        return data;
    }	
	
    
    public Map call(String url, Map<String, String> headers, Map<String, String> textFields, Map<String, String> files){
        Map retVal = new HashMap<>();
        retVal.put("ok", true);
        retVal.put("errMsg", null);
        retVal.put("data", null);
        StringWriter errors = new StringWriter();
        try {
        
	        this.HttpsPost(url, "utf-8", headers);
	        // text fields
	        for (Map.Entry<String, String> entry : textFields.entrySet()) {
	        	this.addFormField(entry.getKey(), entry.getValue());
	        }
	        // files
	        for (Map.Entry<String, String> entry : files.entrySet()) {
	        	this.addFilePart(entry.getKey(), new File(entry.getValue()));
	        }
	        
	        Map response = this.finish();
		    System.out.println("Response: " + response);
		    retVal.put("data", response);
        } catch (ConnectException e) {
        	e.printStackTrace(new PrintWriter(errors));
        	retVal.put("ok", false);
        	retVal.put("errMsg", "0: "+ e.getMessage());
        } catch (NoSuchAlgorithmException | KeyManagementException e) {
        	e.printStackTrace(new PrintWriter(errors));
        	retVal.put("ok", false);
        	retVal.put("errMsg", "1: "+ e.getMessage());
		} catch (MalformedURLException e) {
			e.printStackTrace(new PrintWriter(errors));
        	retVal.put("ok", false);
        	retVal.put("errMsg", "2: "+ e.getMessage());
		} catch (ProtocolException e) {
			e.printStackTrace(new PrintWriter(errors));
        	retVal.put("ok", false);
        	retVal.put("errMsg", "3: "+ e.getMessage());
		} catch (IOException e) {
			e.printStackTrace(new PrintWriter(errors));
        	retVal.put("ok", false);
        	retVal.put("errMsg", "4: "+ e.getMessage());
		}
        
        return retVal;
    }
    
    
	public static void main(String[] args) {
		try {
		    // Set header
		    Map<String, String> headers = new HashMap<>();
		    headers.put("accept", "*/*");
	        headers.put("X-API-KEY", "6e69ad8f-41f2-4736-a6a4-533a29838273");
	        // !!!! row down is incorrect, and call will return 500 status, comment it for 200
	        //headers.put("Content-Type", "multipart/form-data");
	        
	        HttpsPostMultipart multipart = new HttpsPostMultipart();
	        	
		    multipart.HttpsPost("https://tstweb27.kio.kz/api/info/f7c42a666228486eb3936414eb1ea015/print-form", "utf-8", headers);
		    // Add form field
		    //multipart.addFormField("IgnoreDateCertificateValidation", "true");
		    //multipart.addFormField("IsTest", "true");
		    // Add file
		    
		    //multipart.addFilePart("SourceFile", new File("c:\\tmp\\eds\\202306_Terralink_Timesheet_Novossad.pdf"));
		    multipart.addFilePart("SourceFile", new File("e:\\tmp\\eds\\Test Test Test.pdf"));
		    
		   // multipart.addFilePart("SignatureFile", new File("c:\\tmp\\eds\\202306_Terralink_Timesheet_Novossad.pdf_Mukhambetkaliyev Serik_90.sig"));
		    
		    //multipart.addFilePart("SourceFile", new File("c:\\tmp\\eds\\NECF Form 00001054  Vorobieva Alena.xlsx"));
		    //multipart.addFilePart("SignatureFile", new File("c:\\tmp\\eds\\NECF Form 00001054  Vorobieva Alena.xlsx_Voropaev Mikhail_777.sig"));
		    
		    
	        //multipart.HttpsPost("https://tstweb27.kio.kz:5001/api/info/a231f786-29e7-4dac-9104-b422b3693813/print-form", "utf-8", headers);
	        //multipart.addFilePart("SourceFile", new File("c:\\tmp\\eds\\202306_Terralink_Timesheet_Novossad.pdf"));
		    
		    
		    
		    // Print result
		    Map response = multipart.finish();
		    System.out.println("Response: " + response);
		} catch (Exception e) {
		    e.printStackTrace();
		}
	}

}
