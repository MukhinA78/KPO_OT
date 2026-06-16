
package ru.kpopackage;
import java.util.HashMap;
import java.util.Map;

import ru.kpopackage.persistance.BaseRestAnswer;

public class Utils {
	
	public static Map<String, Object> getMapResult(BaseRestAnswer retVal) {
		
		final HashMap<String, Object> r = new HashMap<>();
		r.put("ok", retVal.getOk());
		r.put("errMsg", retVal.getErrMsg());
		r.put("fullTrace", retVal.getFullTrace());
		final Map<String, Object> data = new HashMap<>();
		if (retVal.getData() != null) {
			
			data.put("code", retVal.getData().getCode());
			data.put("codeDescr", retVal.getData().getCodeDescr());
			data.put("contentLength", retVal.getData().getContentLength());
			data.put("contentType", retVal.getData().getContentType());
			data.put("body", retVal.getData().getBody());
			data.put("rawHeaders", retVal.getData().getRawHeaders());
			r.put("data", data);
		}
		return r;
	}
	Utils(){}
}