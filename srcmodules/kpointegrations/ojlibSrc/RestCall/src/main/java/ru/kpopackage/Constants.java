package ru.kpopackage;

import java.util.logging.Logger;

public class Constants {
	
	public static final String LINE = "\r\n";
	public static final String HTTPS = "https";
	public static final String HTTP = "http";
	public static final String POST = "POST";
	public static final String GET = "GET";
	public static final String ERR_MSG = "errMsg";
	public static final String DATA = "data";
	public static final String OK = "ok";
	public static final String CODE_DESCR = "codeDescr";
	public static final String CONTENT_TYPE = "Content-Type";
	public static final String CONTENT_LENGTH = "Content-Length";
	public static final String CONTENT_DISPOSITION = "Content-Disposition";
	public static final String BODY = "body";
	public static final String TLS_V = "TLSv1.2";
	public static final String AUTHORIZATION = "Authorization";
	public static final Logger logger = Logger.getLogger("RestCall");
	
	private Constants() {
		
	}
}
