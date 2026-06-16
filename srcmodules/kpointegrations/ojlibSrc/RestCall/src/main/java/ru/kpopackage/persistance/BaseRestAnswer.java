package ru.kpopackage.persistance;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BaseRestAnswer {
	
	Boolean ok;
	String errMsg;
	String fullTrace;
	AnswerData data;
}
