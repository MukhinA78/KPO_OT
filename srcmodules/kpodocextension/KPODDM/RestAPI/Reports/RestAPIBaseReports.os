package KPODDM::RestAPI::Reports

public Object RestAPIBaseReports inherits KPODDM::RestAPI::RestAPIBase
	override boolean fEnabled = true
	
	override function assoc _PostExecute(assoc res)
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(.params, 'output') || .params.output.format != 'excelBase64'
			return res
		end
		return .getReportData(res.value.data)
	end
	
	function assoc getReportData(RecArray data)
		String fileName, fileExt, sheetName = undefined
		if $KPODDM.isNotEmpty(.params.output, "fileName")
			fileName = .params.output.fileName
			fileExt = Str.Elements(Str.String(fileName), ".")[-1]
		else
			fileExt = 'xlsx'
			fileName = Str.Format("%1.%2", .fAction, fileExt)
		end
		String mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType(fileExt)
		
		if $KPODDM.isNotEmpty(.params.output, "sheetName")
			sheetName = .params.output.sheetName
		end
		
		String tempPath = $Kernel.FileUtils.GetTempDirWithName('kpoddm')
		String tempFilePath = Str.Format('%1%2.%3', tempPath, GUID.ToString(GUID.CreateRandom()), fileExt)
		assoc res = $KPODDM.ReportUtils.generateExcelReportFile(tempFilePath, data, sheetName)
		if !res.ok
			return res
		end
		
		res = $KPODDM.Utils.readFileToBytes(tempFilePath, /*deleteAfterRead*/true)
		if !res.ok
			return res
		end

		assoc retVal = $KPODDM.ok(assoc{'data': Bytes.ToBase64(res.value)})
		retVal.value.contentType = mimeType
		retVal.value.fileName = fileName
		return retVal
	end
	
	/* Example
		{
			"filters": {
				"projectId": 123,
				"contractorId": 456
			},
			"pagination": {
				"pageNumber": 1,
				"pageSize": 10
			},
			"output": {
				"format": "excelBase64",
				"fileName": "DDM report.xlsx",
				"sheetName": "Report sheet"
			}
		}
	 */
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'filters', Assoc.AssocType, false})		// JSON object with filters params
		recArray.addRecord(.paramsDef, {'pagination', Assoc.AssocType, false})	// JSON object with pagination params
		recArray.addRecord(.paramsDef, {'output', Assoc.AssocType, false})		// JSON object with output params
	end
end
