package ru.kpopackage.persistance;


import java.util.Map;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AnswerData {
	
	int code;
	String codeDescr;
	int contentLength;
	String contentType;
	String body;
	Map<String, Object> rawHeaders;
}
