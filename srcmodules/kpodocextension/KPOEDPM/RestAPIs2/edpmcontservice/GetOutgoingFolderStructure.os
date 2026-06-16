package KPOEDPM::RestAPIs2::edpmcontservice

public Object GetOutgoingFolderStructure inherits KPOEDPM::RestAPIs2::edpmcontservice::edpmcontservice

	override	String	fAction = "GetOutgoingFolderStructure"

	override function List GetPrototypes()

		List		prototypes

		prototypes = { @prototypes,
						{ 'folderid'	, IntegerType	, 'Folder ID'		, false	,	undefined }
		}


		return prototypes

	end


	override function Void SubclassExecute(
		ObjRef		self )

		objRef		prgCtx = self.fPrgCtx
		Integer		folderID = self.fEnvelope.folderid
		Assoc		res = $KPOEDPM.ServiceUtils.getFolderStructureByID( prgCtx, folderID )
		
		self.fResult = res

	end

end
