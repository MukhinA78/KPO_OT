package KPODDM::RestAPI

public Object DDMExport inherits KPODDM::RestAPI::RestAPIs2
	
	override	String	fAction = 'DDMExport'

	override function Void SubclassExecute(ObjRef self)
		Assoc dataDDM = Web.FromJSON(self.fEnvelope.dataDDM)
		List columns = Web.FromJSON(self.fEnvelope.columns)
		List data = Web.FromJSON(self.fEnvelope.data)
		Integer disciplineColNum = self.fEnvelope.disciplineColNum
		
		String tempFolderPath = $Kernel.FileUtils.GetTempDirWithName('kpoddm')
		String filePath = Str.Format( '%1%2.xlsx', tempFolderPath, GUID.ToString(GUID.CreateRandom()))
		
		Assoc res = $KPODDM.Utils.prepareExcelTemplate(filePath, dataDDM, columns, data, disciplineColNum)
		if !res.ok
			.SetError(res.errMsg)
			return
		end
		
		res = $KPODDM.Utils.readFileToBytes(filePath)
		if !res.ok
			.SetError(res.errMsg)
			return
		end
		Bytes docBytes = res.value
		String docBase64 = Bytes.ToBase64(docBytes)
		File.Delete(filePath)
		
		self.fResult = Assoc{
			'data': docBase64
		}
		

	end

	override function List GetPrototypes()

		List    prototypes
		
		prototypes = {@prototypes, {'dataDDM', StringType, 'DDM Contract/ConrtactNumber/Project Name', false}}
		prototypes = {@prototypes, {'columns', StringType, 'DDM Column Names', false}}
		prototypes = {@prototypes, {'data', StringType, 'DDM data', false}}
		prototypes = {@prototypes, {'disciplineColNum', IntegerType, 'DDM data', false}}

		return prototypes

	end

end
