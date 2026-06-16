package KPODDM::RestAPI

public Object DocumentsFromExcelFile inherits KPODDM::RestAPI::RestAPIs2
	
	override	String	fAction = 'DocumentsFromExcelFile'

	override function Void SubclassExecute(ObjRef self)
		
		String docBase64 = self.fEnvelope.docBase64 != 'null' ? self.fEnvelope.docBase64 : Undefined
		String tempFolderPath = $Kernel.FileUtils.GetTempDirWithName('kpoddm')
		String filePath = Str.Format( '%1%2.xlsx', tempFolderPath, GUID.ToString(GUID.CreateRandom()))
		Integer MDRColumnsRowIndex = IsFeature(self.fEnvelope, 'dataRowNum') ? self.fEnvelope.dataRowNum : $KPODDM.MDRColumnsRowIndex
		
		docBase64 = IsDefined(docBase64) ? Str.ReplaceAll(docBase64, ' ', '+') : docBase64
		
		Bytes docBytes = Bytes.FromBase64(docBase64)
		File docFile = File.Open(filePath, File.WriteBinMode)
		File.WriteBytes(docFile, docBytes)
		
		Assoc res = $KPODDM.Utils.readExcelToList(filePath)
		if !res.ok
			.SetError(res.errMsg)
			File.Close(docFile)
			File.Delete(docFile)
			return
		end
		
		if !(res.value[MDRColumnsRowIndex][1] == $KPODDM.MDRColumns[1])
			string errMsg = Str.Format([KPODDM_ERROR.MDRIsNotValid], MDRColumnsRowIndex, $KPODDM.MDRColumns[1])
			.SetError(errMsg)
			File.Close(docFile)
			File.Delete(docFile)
			return
		end
		
		File.Close(docFile)
		File.Delete(docFile)
			
		self.fResult = Assoc{
			'columns': res.value[MDRColumnsRowIndex],
			'data': res.value[MDRColumnsRowIndex + 1 :]
		}
		

	end

	override function List GetPrototypes()

		List    prototypes
		
		prototypes = {@prototypes, {'docBase64', StringType, 'Base64 of document', false}}
		prototypes = {@prototypes, {'dataRowNum', IntegerType, 'DDM data', true}}

		return prototypes

	end

end
