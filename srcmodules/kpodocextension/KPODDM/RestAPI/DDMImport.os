package KPODDM::RestAPI

public Object DDMImport inherits KPODDM::RestAPI::RestAPIs2
	
	override	String	fAction = 'DDMImport'

	override function Void SubclassExecute(ObjRef self)
		
		String docBase64 = self.fEnvelope.docBase64 != 'null' ? self.fEnvelope.docBase64 : Undefined
		String tempFolderPath = $Kernel.FileUtils.GetTempDirWithName('kpoddm')
		String filePath = Str.Format( '%1%2.xlsx', tempFolderPath, GUID.ToString(GUID.CreateRandom()))
		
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
		File.Close(docFile)
		File.Delete(docFile)
			
		self.fResult = Assoc{
			'dataDDM': Assoc{
				'contractorName': res.value[1][2],
				'contractNumber': res.value[2][2],
				'projectName': res.value[3][2]
			},
			'columns': res.value[6],
			'data': res.value[7 :]
		}
		

	end

	override function List GetPrototypes()

		List    prototypes
		
		prototypes = {@prototypes, {'docBase64', StringType, 'Base64 of document', false}}
		prototypes = {@prototypes, {'dataRowNum', IntegerType, 'DDM data', true}}

		return prototypes

	end

end
