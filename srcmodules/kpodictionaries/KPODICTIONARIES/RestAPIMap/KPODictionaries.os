package KPODICTIONARIES::RestAPIMap

public object KPODictionaries inherits RESTIMPL::RESTAPIMap
	override boolean fEnabled = true
	//http://kpoapp08.kio.kz/otcs/livelink.exe/api/v1/kpobinder/getTestData/123
	override list fMap = {
		{'GET	  | api/v2/kpodictionaries/getInitialData',							'kpodictionaries|GetInitialData'},
		{'GET	  | api/v2/kpodictionaries/getDictionaries',						'kpodictionaries|GetDictionaries'},
		{'GET     | api/v1/kpodictionaries/GetAdditionalRegionsSettings/{1}',		'kpodictionaries|GetAdditionalRegionsSettings|type|{1}'},
		{'GET     | api/v2/kpodictionaries/GetDictionaryStructure/{1}',				'kpodictionaries|GetDictionaryStructure|dict_id|{1}'},
		{'POST    | api/v2/kpodictionaries/exportDictionaryToFile/{1}',				'kpodictionaries|exportDictionaryToFile|dict_id|{1}'},
		{'POST    | api/v2/kpodictionaries/importDictionaryFromFile',				'kpodictionaries|importDictionaryFromFile'},
		{'POST    | api/v2/kpodictionaries/importDictionaryDataFromFile',			'kpodictionaries|importDictionaryDataFromFile'},
		{'GET     | api/v2/kpodictionaries/livesearch',								'kpodictionaries|GetLiveSearchData'}, 
		{'GET	  | api/v2/kpodictionaries/getRecord',								'kpodictionaries|GetRecord'},
		{'GET	  | api/v2/kpodictionaries/getRecordDisplayValue',					'kpodictionaries|GetRecordDisplayValue'},
		{'POST	  | api/v2/kpodictionaries/AddPermission',							'kpodictionaries|AddPermission'},
		{'POST	  | api/v2/kpodictionaries/getMainDictionaries/{1}',				'kpodictionaries|getMainDictionaries|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/getDictionaryAttrs/{1}',					'kpodictionaries|getDictionaryAttrs|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/saveCascadeStructure/{1}',				'kpodictionaries|saveCascadeStructure|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/saveCascadeFilter',						'kpodictionaries|saveCascadeFilter'},
		{'POST	  | api/v2/kpodictionaries/getCascadeFilters/{1}/{2}',				'kpodictionaries|getCascadeFilters|primary_dict_id|{1}|secondary_dict_id|{2}'},
		{'POST	  | api/v2/kpodictionaries/getPrimaryDicts/{1}',					'kpodictionaries|getPrimaryDicts|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/getSecondaryDicts/{1}',					'kpodictionaries|getSecondaryDicts|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/UpdateDictionaryStructure/{1}',			'kpodictionaries|UpdateDictionaryStructure|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/DeleteDictionaryStructure/{1}',			'kpodictionaries|DeleteDictionaryStructure|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/SaveDictionaryStructure',				'kpodictionaries|SaveDictionaryStructure'},
		{'POST	  | api/v2/kpodictionaries/GetPermissionsForRecord',				'kpodictionaries|GetPermissionsForRecord'},
		{'POST	  | api/v2/kpodictionaries/DelPermissionsForRecord',				'kpodictionaries|DelPermissionsForRecord'},
		{'POST	  | api/v2/kpodictionaries/saveValue',								'kpodictionaries|SaveValue'},
		{'POST	  | api/v2/kpodictionaries/deleteRecord',							'kpodictionaries|DeleteRecord'},
		{'POST	  | api/v2/kpodictionaries/GetDictionaryFieldsForUI',				'kpodictionaries|GetDictionaryFieldsForUI'},
		{'POST	  | api/v2/kpodictionaries/getDictionaryColumns/{1}',				'kpodictionaries|GetDictionaryColumns|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/getDictionaryData/{1}',					'kpodictionaries|GetDictionaryData|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/getDictionaryDataForUI/{1}',				'kpodictionaries|getDictionaryDataForUI|dict_id|{1}'},
		{'POST	  | api/v2/kpodictionaries/putValuesToMultiDictAttribute/{1}',		'kpodictionaries|PutValuesToMultiDictAttribute|attribute_value|{1}'},
		{'POST	  | api/v2/kpodictionaries/removeValuesToMultiDictAttribute/{1}',	'kpodictionaries|RemoveValuesToMultiDictAttribute|attribute_value|{1}'},
		{'POST	  | api/v2/kpodictionaries/returnHistoryData/{1}',					'kpodictionaries|ReturnHistoryData|attribute_value|{1}'},
		{'POST	  | api/v2/kpodictionaries/generateNewValue',						'kpodictionaries|generateNewValue'},
		{'POST	  | api/v2/kpodictionaries/exportToXlsx/{1}/{2}',					'kpodictionaries|exportToXlsx|dict_id|{1}|table_name|{2}'},
		{'GET	  | api/v2/kpodictionaries/getMDictDisplayValue',					'kpodictionaries|GetMDictDisplayValue'},
		{'POST	  | api/v2/kpodictionaries/uploadAssyncReport/{1}',					'kpodictionaries|uploadAssyncReport|table_name|{1}'}
	}
end