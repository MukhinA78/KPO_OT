package KPODDM::RestAPI

public Object RestAPIMap inherits RESTIMPL::RESTAPIMap
	
	override	Boolean	fEnabled = True
	override	List	fMap = {
		{'POST	| api/v2/ddm/documents-from-excel-file',				'ddm|DocumentsFromExcelFile'},
		{'POST	| api/v2/ddm/ddm-export',								'ddm|DDMExport'},
		{'POST	| api/v2/ddm/ddm-import',								'ddm|DDMImport'},
		{'GET	| api/v2/ddm/GetDisciplinesExtendedList',				'ddm|GetDisciplinesExtendedList'},
		{'GET	| api/v2/ddm/GetDisciplineExtendedData',				'ddm|GetDisciplineExtendedData'},
		{'GET	| api/v2/ddm/GetDisciplinesForMatrix',					'ddm|GetDisciplinesForMatrix'},
		{'GET	| api/v2/ddm/GetDisciplinesExtendedByProject',			'ddm|GetDisciplinesExtendedByProject'},
		{'PUT 	| api/v2/ddm/UpdateDisciplineExtended',					'ddm|UpdateDisciplineExtended'},
		{'POST 	| api/v2/ddm/CreateDisciplineProject',					'ddm|CreateDisciplineProject'},
		{'DELETE 	| api/v2/ddm/DeleteDisciplineProject',				'ddm|DeleteDisciplineProject'},
		{'DELETE 	| api/v2/ddm/DeleteDisciplineProjectUser',			'ddm|DeleteDisciplineProjectUser'},
		{'GET 	| api/v2/ddm/GetMatrixList',							'ddm|GetMatrixList'},
		{'GET	| api/v2/ddm/GetMatrixData',							'ddm|GetMatrixData'},
		{'POST	| api/v2/ddm/CreateMatrix',								'ddm|CreateMatrix'},
		{'POST	| api/v2/ddm/CreateDocument',							'ddm|CreateDocument'},
		{'POST	| api/v2/ddm/CreateDocuments',							'ddm|CreateDocuments'},
		{'PUT 	| api/v2/ddm/UpdateMatrix',								'ddm|UpdateMatrix'},
		{'PUT	| api/v2/ddm/UpdateDocument',							'ddm|UpdateDocument'},
		{'DELETE 	| api/v2/ddm/DeleteMatrix',							'ddm|DeleteMatrix'},
		{'DELETE 	| api/v2/ddm/DeleteDocument',						'ddm|DeleteDocument'},
		{'DELETE 	| api/v2/ddm/DeleteDocuments',						'ddm|DeleteDocuments'},
		{'GET	| api/v2/ddm/reports/GetCurrentDDMs',					'ddm|GetCurrentDDMs'},
		{'GET	| api/v2/ddm/reports/GetDisciplineCompletionChart',		'ddm|GetDisciplineCompletionChart'},
		{'GET	| api/v2/ddm/reports/GetDDMsDueSoon',					'ddm|GetDDMsDueSoon'},
		{'GET	| api/v2/ddm/reports/GetCurrentWorkloadByDiscipline',	'ddm|GetCurrentWorkloadByDiscipline'},
		{'POST	| api/v2/ddm/RunWF',									'ddm|DDMRunWF'},
		{'POST	| api/v2/ddm/ExecuteWFAction',							'ddm|ExecuteWFAction'},
		{'PUT 	| api/v2/ddm/UpdateMatrixStatus',						'ddm|UpdateMatrixStatus'},
		{'GET 	| api/v2/ddm/reports/GetAuditList',						'ddm|GetAuditList'},
		{'GET	| api/v2/ddm/GetEngineerProjectsForReplace',			'ddm|GetEngineerProjectsForReplace'},
		{'PUT	| api/v2/ddm/ReplaceEngineerInProjects',				'ddm|ReplaceEngineerInProjects'},
		{'GET	| api/v2/ddm/GetEngineerEditableDisciplinesByProject',	'ddm|GetEngineerEditableDisciplinesByProject'},
		{'GET	| api/v2/ddm/test/RunAgent',							'ddm|RunAgent'},
		{'POST	| api/v2/ddm/test/SetWFAttrs',							'ddm|SetWFAttrs'}
	}

end
